<?php

namespace Tests\Feature;

use App\Events\LocationsSent;
use App\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Http\UploadedFile;
use Illuminate\Support\Facades\Event;
use Illuminate\Support\Facades\Storage;
use Illuminate\Support\Facades\URL;
use Tests\TestCase;

class CarpoolTest extends TestCase
{
    use RefreshDatabase;

    private const CAR = ['model' => 'Sedan', 'color' => 'Red', 'license' => 'ABC12345', 'userLicense' => '12345678'];
    private const TRIP = ['time' => '14:00', 'endPointLatitude' => 30.1, 'endPointLongitude' => 31.1];
    private const RIDE = ['startPointLatitude' => 30, 'startPointLongitude' => 31, 'availableSeats' => '3'];
    private const REQUEST = ['meetPointLatitude' => 30, 'meetPointLongitude' => 31, 'numberOfNeededSeats' => '2'];

    private function registerUser(int $n): User
    {
        $data = [
            'name' => "Test $n", 'email' => "test$n@gmail.com", 'password' => 'example+&123',
            'phoneNumber' => "0110000000$n", 'nationalId' => "2000000000000$n",
        ];
        if ($n === 1) {
            $data['car'] = self::CAR;
        }
        $this->postJson('/api/register', $data)->assertOk()->assertJson(['status' => 'done']);
        return User::whereEmail($data['email'])->firstOrFail();
    }

    public function test_registration_verification_and_login()
    {
        $driver = $this->registerUser(1);
        $credentials = ['email' => $driver->email, 'password' => 'example+&123'];
        $this->postJson('/api/login', $credentials)->assertJson(['error' => 'Please Verify Your Mail']);
        $this->getJson('/api/email/verify/'.$driver->id)->assertStatus(401);
        $this->get(URL::signedRoute('verification.verify', ['id' => $driver->id]))->assertRedirect('/');
        $login = $this->postJson('/api/login', $credentials)->assertOk();
        $this->assertSame($driver->getGravatar(), $login->json('user.profile.picture'));
        $this->assertSame('Sedan', $login->json('user.car.carModel'));
        $this->assertArrayNotHasKey('password', $login->json('user'));
        $this->postJson('/api/login', ['email' => $driver->email, 'password' => 'wrong'])
            ->assertJson(['error' => 'Unauthorized']);
    }

    public function test_edit_validates_unique_phone_and_car_and_persists_changes()
    {
        $driver = $this->registerUser(1);
        $user = $this->registerUser(2);
        $edit = ['user_id' => $user->id, 'name' => 'New', 'password' => 'new-password', 'phoneNumber' => '01100000009'];
        $this->actingAs($user, 'sanctum');
        $this->putJson('/api/user', $edit)->assertJson(['status' => 'done']);
        $this->assertSame($edit['phoneNumber'], $user->fresh()->phoneNumber);
        $this->putJson('/api/user', ['phoneNumber' => $driver->phoneNumber] + $edit)->assertJson(['status' => 'undone']);
        $this->putJson('/api/user', ['car' => self::CAR] + $edit)->assertJson(['status' => 'undone']);
        $this->actingAs($driver, 'sanctum');
        $this->putJson('/api/user', ['car' => self::CAR, 'user_id' => $driver->id, 'phoneNumber' => $driver->phoneNumber] + $edit)
            ->assertJson(['status' => 'done']);
    }

    public function test_profile_images_and_reviews()
    {
        Storage::fake('public');
        $user = $this->registerUser(2);
        $this->actingAs($user, 'sanctum');
        $id = ['userId' => $user->id];
        $this->postJson('/api/updateProfilePicture', $id)->assertJson(['status' => 'undone']);
        $file = UploadedFile::fake()->image('avatar.png');
        $this->post('/api/updateProfilePicture', $id + ['picture' => $file])->assertJson(['status' => 'done']);
        $path = $user->profile->picture;
        Storage::disk('public')->assertExists($path);
        foreach ([3, 4] as $rate) {
            $this->postJson('/api/review', $id + ['rate' => $rate])->assertJson(['status' => 'done']);
        }
        $this->getJson('/api/user?userId='.$user->id)
            ->assertJson(['profile' => ['picture' => url('storage/'.$path), 'totalReview' => 3.5, 'services' => 2]]);
    }

    private function sendRequest(): array
    {
        $driver = $this->registerUser(1);
        $passenger = $this->registerUser(2);
        $this->actingAs($driver, 'sanctum');
        $this->postJson('/api/ride', self::RIDE + self::TRIP + ['userId' => $driver->id])->assertJson(['status' => 'done']);
        $this->actingAs($passenger, 'sanctum');
        $this->postJson('/api/request', self::REQUEST + self::TRIP + ['userId' => $passenger->id])->assertJson(['status' => 'done']);
        $ride = $driver->rides()->firstOrFail();
        $request = $passenger->requests()->firstOrFail();
        $ids = ['rideId' => $ride->id, 'requestId' => $request->id];
        $this->putJson('/api/sendRequest', $ids)->assertJson(['status' => 'done']);
        return [$ride, $request, $ids];
    }

    public function test_accepted_ride_stays_a_list_and_cancellation_releases_seats_once()
    {
        [$ride, $request, $ids] = $this->sendRequest();
        $url = '/api/availableRides?requestId='.$request->id;
        $before = $this->getJson($url)->assertJsonCount(1, 'rides');
        $this->actingAs($ride->user, 'sanctum');
        $this->putJson('/api/acceptRequest', $ids)->assertJson(['status' => 'done']);
        $this->actingAs($ride->user, 'sanctum');
        $this->putJson('/api/acceptRequest', $ids)->assertJson(['status' => 'unAvailable']);
        $this->actingAs($request->user, 'sanctum');
        $this->getJson($url)->assertJson(['rides' => [['id' => $ride->id, 'availableSeats' => 1]], 'price' => $before->json('price')]);
        $this->getJson('/api/allRequests?userId='.$request->user_id)->assertJson(['requests' => [['response' => true, 'neededSeats' => 2]]]);
        $this->actingAs($ride->user, 'sanctum');
        $this->putJson('/api/cancelRequest', $ids + ['userId' => $ride->user_id])->assertJson(['status' => 'done']);
        $this->assertSame(3, $ride->fresh()->availableSeats);
        $this->assertNull($request->fresh()->ride_id);
    }

    public function test_pending_cancellation_does_not_create_extra_seats()
    {
        [$ride, $request, $ids] = $this->sendRequest();
        $this->actingAs($request->user, 'sanctum');
        $this->putJson('/api/cancelRequest', $ids + ['userId' => $request->user_id])->assertJson(['status' => 'done']);
        $this->assertSame(3, $ride->fresh()->availableSeats);
        $this->actingAs($request->user, 'sanctum');
        $this->putJson('/api/cancelRequest', $ids + ['userId' => $request->user_id])->assertJson(['status' => 'undone']);
    }

    public function test_notifications_refer_to_the_correct_request()
    {
        [$ride, $first, $ids] = $this->sendRequest();
        $second = $first->fresh()->replicate();
        $second->save();
        $ids['requestId'] = $second->id;
        $this->actingAs($ride->user, 'sanctum');
        $this->putJson('/api/acceptRequest', $ids)->assertJson(['status' => 'done']);
        $this->actingAs($second->user, 'sanctum');
        $query = '?userId='.$second->user_id;
        $this->getJson('/api/getUnReadNotificationsCount'.$query)->assertJson(['count' => 1]);
        $this->getJson('/api/notifications'.$query)->assertJson(['notifications' => [['data' => ['requestId' => $second->id]]]]);
        $this->getJson('/api/getUnReadNotificationsCount'.$query)->assertJson(['count' => 0]);
        $this->actingAs($ride->user, 'sanctum');
        $this->putJson('/api/cancelRide', $ids)->assertJson(['status' => 'done']);
        $this->assertNull($second->fresh()->ride_id);
        $this->assertFalse($second->fresh()->response);
    }

    public function test_trip_edits_rejection_location_and_deletion()
    {
        [$ride, $request, $ids] = $this->sendRequest();
        $this->actingAs($ride->user, 'sanctum');
        $this->putJson('/api/rejectRequest', $ids)->assertJson(['status' => 'done']);
        $this->assertNull($request->fresh()->ride_id);
        $this->actingAs($request->user, 'sanctum');
        $this->putJson('/api/request', $ids + self::REQUEST + self::TRIP)->assertJson(['status' => 'done']);
        $this->actingAs($ride->user, 'sanctum');
        $this->putJson('/api/ride', $ids + self::RIDE + self::TRIP + ['available' => '0'])->assertJson(['status' => 'done']);
        $this->getJson('/api/allRides?userId='.$ride->user_id)->assertJson(['rides' => [['available' => false]]]);
        $this->actingAs($request->user, 'sanctum');
        $this->getJson('/api/availableRides?requestId='.$request->id)->assertJsonCount(0, 'rides');
        Event::fake([LocationsSent::class]);
        $this->actingAs($ride->user, 'sanctum');
        $this->postJson('/api/userLocation', $ids + ['userId' => $ride->user_id, 'locationLatitude' => 30, 'locationLongitude' => 31])->assertOk();
        Event::assertDispatched(LocationsSent::class, function ($event) use ($ride) {
            return $event->broadcastOn()->name === 'private-ride.'.$ride->id;
        });
        $this->actingAs($request->user, 'sanctum');
        $this->deleteJson('/api/request', $ids)->assertJson(['status' => 'done']);
        $this->actingAs($ride->user, 'sanctum');
        $this->deleteJson('/api/ride', $ids)->assertJson(['status' => 'done']);
        $this->deleteJson('/api/user', ['userId' => $ride->user_id])->assertJson(['status' => 'done']);
        $this->assertDatabaseMissing('cars', ['user_id' => $ride->user_id]);
    }

    public function test_web_profile_edit_preserves_license_and_updates_phone()
    {
        $driver = $this->registerUser(1);
        $this->actingAs($driver);
        foreach (['/home', '/rides', '/rides/create', '/requests', '/requests/create', '/showCarForm'] as $page) {
            $this->get($page)->assertOk();
        }
        $this->get(route('users.showProfile', $driver->id))->assertOk();
        $this->get(route('profile.edit', $driver->id))->assertOk()->assertSee('ABC12345');
        $this->post(route('profile.update', $driver->id), self::CAR + [
            'name' => $driver->name, 'email' => $driver->email, 'phoneNumber' => '01100000009',
        ])->assertRedirect(route('users.showProfile', $driver->id));
        $this->assertSame('01100000009', $driver->fresh()->phoneNumber);
    }

    public function test_web_ride_search_excludes_distant_destinations()
    {
        [$ride, $request] = $this->sendRequest();
        $far = $ride->replicate();
        $far->destinationLatitude = 55;
        $far->save();
        $this->actingAs($request->user)
            ->get(route('requests.viewAvailableRides', $request->id))
            ->assertOk()->assertViewHas('rides', function ($rides) use ($ride) {
                return $rides->modelKeys() === [$ride->id];
            });
    }

    public function test_web_accept_then_cancel_restores_seats_and_filters_requests()
    {
        [$ride, $request] = $this->sendRequest();
        $large = $request->fresh()->replicate();
        $large->neededSeats = 4;
        $large->save();
        $this->actingAs($ride->user)
            ->get(route('rides.viewSentRequests', $ride->id))
            ->assertOk()->assertViewHas('requests', function ($requests) use ($request) {
                return $requests->modelKeys() === [$request->id];
            });
        $this->post(route('rides.acceptRequest', [$request->id, $ride->id]))
            ->assertOk()->assertViewHas('requests', function ($requests) {
                return $requests->isEmpty();
            });
        $this->assertSame(1, $ride->fresh()->availableSeats);
        $this->actingAs($request->user)
            ->post(route('requests.cancelRide', [$request->id, $ride->id]))
            ->assertRedirect(route('requests.index'));
        $this->assertSame(3, $ride->fresh()->availableSeats);
    }

    public function test_unavailable_and_invalid_requests_have_predictable_responses()
    {
        $this->postJson('/api/email/resend')->assertStatus(401);
        $this->actingAs($this->registerUser(3), 'sanctum');
        $this->getJson('/api/user?userId=999')->assertNotFound();
        $this->getJson('/api/notifications?userId=999')->assertNotFound();
        $this->postJson('/api/request', self::REQUEST + self::TRIP + ['userId' => 999])->assertJson(['status' => 'undone']);
        [$ride, $request, $ids] = $this->sendRequest();
        $ride->update(['available' => false]);
        $this->actingAs($ride->user, 'sanctum');
        $this->putJson('/api/acceptRequest', $ids)->assertJson(['status' => 'unAvailable']);
        $this->assertFalse($request->fresh()->response);
    }

    public function test_passenger_fallback_and_existing_gravatar_urls_use_https()
    {
        $passenger = $this->registerUser(2);
        $this->actingAs($passenger, 'sanctum');
        $url = 'https://gravatar.com/avatar/'.md5($passenger->email);
        $this->assertSame($url, $passenger->getGravatar());
        $this->getJson('/api/user?userId='.$passenger->id)->assertJson(['profile' => ['picture' => $url]]);
        $passenger->profile->update(['picture' => str_replace('https:', 'http:', $url)]);
        $passenger->markEmailAsVerified();
        $this->postJson('/api/login', ['email' => $passenger->email, 'password' => 'example+&123'])
            ->assertJson(['user' => ['profile' => ['picture' => $url]]]);
    }

    public function test_accepted_seat_count_cannot_change_before_cancellation()
    {
        [$ride, $request, $ids] = $this->sendRequest();
        $this->actingAs($ride->user, 'sanctum');
        $this->putJson('/api/acceptRequest', $ids)->assertJson(['status' => 'done']);
        $this->actingAs($request->user, 'sanctum');
        $this->putJson('/api/request', ['numberOfNeededSeats' => '4'] + $ids + self::REQUEST + self::TRIP)
            ->assertJson(['status' => 'undone']);
        $this->actingAs($request->user)->put(route('requests.update', $request->id),
            ['neededSeats' => 4] + $request->toArray())->assertRedirect(route('requests.index'));
        $this->assertSame(2, $request->fresh()->neededSeats);
        $this->actingAs($request->user, 'sanctum');
        $this->putJson('/api/cancelRequest', $ids + ['userId' => $request->user_id])->assertJson(['status' => 'done']);
        $this->assertSame(3, $ride->fresh()->availableSeats);
    }

    public function test_api_deletion_restores_accepted_seats_once()
    {
        [$ride, $request, $ids] = $this->sendRequest();
        $this->actingAs($ride->user, 'sanctum');
        $this->putJson('/api/acceptRequest', $ids)->assertJson(['status' => 'done']);
        $this->actingAs($request->user, 'sanctum');
        $this->deleteJson('/api/request', $ids)->assertJson(['status' => 'done']);
        $this->actingAs($request->user, 'sanctum');
        $this->deleteJson('/api/request', $ids)->assertJson(['status' => 'already deleted']);
        $this->assertSame(3, $ride->fresh()->availableSeats);
    }

    public function test_web_deletion_restores_only_accepted_seats()
    {
        [$ride, $request, $ids] = $this->sendRequest();
        $pending = $request->fresh()->replicate();
        $pending->save();
        $this->actingAs($request->user)->delete(route('requests.destroy', $pending->id))->assertRedirect(route('requests.index'));
        $this->assertSame(3, $ride->fresh()->availableSeats);
        $this->actingAs($ride->user, 'sanctum');
        $this->putJson('/api/acceptRequest', $ids)->assertJson(['status' => 'done']);
        $this->actingAs($request->user, 'web')->delete(route('requests.destroy', $request->id))->assertRedirect(route('requests.index'));
        $this->assertSame(3, $ride->fresh()->availableSeats);
    }

    public function test_mobile_bearer_tokens_can_be_revoked()
    {
        $driver = $this->registerUser(1);
        $driver->markEmailAsVerified();
        $url = '/api/allRides?userId='.$driver->id;
        $this->getJson($url)->assertUnauthorized();
        $login = $this->postJson('/api/login', ['email' => $driver->email, 'password' => 'example+&123']);
        $this->withToken($login->json('token'))->getJson($url)->assertOk();
        $this->postJson('/api/logout')->assertJson(['status' => 'done']);
        auth()->forgetGuards();
        $this->getJson($url)->assertUnauthorized();
    }

    public function test_driver_and_passenger_actions_are_separate()
    {
        [$ride, $request, $ids] = $this->sendRequest();
        $this->actingAs($request->user, 'sanctum');
        $this->putJson('/api/acceptRequest', $ids)->assertNotFound();
        $this->deleteJson('/api/ride', $ids)->assertNotFound();
        $this->deleteJson('/api/user', ['userId' => $ride->user_id])->assertForbidden();
        $this->getJson('/api/user?userId='.$ride->user_id)
            ->assertJsonMissingPath('email')->assertJsonMissingPath('phoneNumber')
            ->assertJsonMissingPath('nationalId')->assertJsonMissingPath('car.userLicense');
        $this->actingAs($ride->user, 'sanctum');
        $this->putJson('/api/acceptRequest', $ids)->assertJson(['status' => 'done']);
        $this->getJson('/api/user?userId='.$request->user_id)
            ->assertJsonPath('phoneNumber', $request->user->phoneNumber);
    }

    public function test_private_tracking_requires_a_driver_or_accepted_passenger()
    {
        [$ride, $request, $ids] = $this->sendRequest();
        $channel = ['channel_name' => 'private-ride.'.$ride->id, 'socket_id' => '123.456'];
        config([
            'broadcasting.default' => 'pusher',
            'broadcasting.connections.pusher.app_id' => '123',
            'broadcasting.connections.pusher.key' => 'testing',
            'broadcasting.connections.pusher.secret' => 'testing',
            'broadcasting.connections.pusher.options.cluster' => 'eu',
        ]);
        require base_path('routes/channels.php');

        $this->actingAs($request->user, 'sanctum');
        $this->postJson('/api/broadcasting/auth', $channel)->assertForbidden();
        $this->actingAs($ride->user, 'sanctum');
        $this->postJson('/api/broadcasting/auth', $channel)->assertOk()->assertJsonStructure(['auth']);
        $this->putJson('/api/acceptRequest', $ids)->assertJson(['status' => 'done']);
        $this->actingAs($request->user, 'sanctum');
        $this->postJson('/api/broadcasting/auth', $channel)->assertOk()->assertJsonStructure(['auth']);
    }

    public function test_web_profiles_show_contact_details_only_to_matched_users()
    {
        [$ride, $request, $ids] = $this->sendRequest();
        $driver = $ride->user;
        $url = route('users.showProfile', $driver->id);
        $this->actingAs($request->user, 'web')->get($url)->assertOk()
            ->assertSee($driver->name)->assertDontSee($driver->phoneNumber)
            ->assertDontSee($driver->email)->assertDontSee($driver->car->userLicense);
        $this->get(route('profile.edit', $driver->id))->assertNotFound();
        $this->actingAs($driver, 'sanctum')->putJson('/api/acceptRequest', $ids)->assertJson(['status' => 'done']);
        $this->actingAs($request->user, 'web')->get($url)->assertOk()
            ->assertSee($driver->phoneNumber)->assertDontSee($driver->car->userLicense);
    }
}
