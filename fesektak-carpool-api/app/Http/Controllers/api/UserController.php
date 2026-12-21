<?php

namespace App\Http\Controllers\api;
use App\Events\LocationsSent;
use App\Http\Controllers\Controller;
use Illuminate\Support\Facades\Auth;
use App\User;
use App\Car;
use App\Profile;
use Illuminate\Support\Facades\Validator;
use Illuminate\Support\Facades\Hash;
use Illuminate\Validation\Rule;

class UserController extends Controller
{
    private array $content = [];

    public function updateProfilePicture()
    {
        abort_unless((string) request('userId') === (string) request()->user()->id, 403);
        $user = User::findOrFail(request('userId'));
        $validator = Validator::make(request()->all(), ['picture' => ['required', 'image']]);
        if ($validator->fails()) {
            return response()->json(['status' => 'undone', 'details' => $validator->errors()->all()]);
        }

        $path = request('picture')->store('uploads', 'public');
        $user->profile->update(['picture' => $path]);
        return response()->json(['status' => 'done']);
    }

    public function login()
    {
        $credentials = request()->validate(['email' => 'required|string', 'password' => 'required|string']);
        if (!Auth::guard('web')->once($credentials)) {
            return response()->json(['error' => 'Unauthorized']);
        }

        $user = Auth::guard('web')->user();
        if (!$user->hasVerifiedEmail()) {
            return response()->json(['error' => 'Please Verify Your Mail']);
        }

        return response()->json([
            'user' => $this->profileResponse($user),
            'token' => $user->createToken('mobile', ['*'], now()->addDays(30))->plainTextToken,
        ]);
    }

    public function logout()
    {
        request()->user()->currentAccessToken()->delete();

        return response()->json(['status' => 'done']);
    }

    public function getById()
    {
        $user = $this->profileResponse(User::findOrFail(request('userId')));
        $viewer = request()->user();
        if (!$viewer->is($user)) {
            $user->makeHidden(['nationalId', 'email', 'email_verified_at']);
            $user->car?->makeHidden(['userLicense']);
            if (!$viewer->sharesRideWith($user)) {
                $user->makeHidden('phoneNumber');
                $user->car?->makeHidden('license');
            }
        }
        return $user;
    }

    private function profileResponse(User $user): User
    {
        $user->load('profile', 'car');
        $picture = optional($user->profile)->picture;
        if (!$picture || strpos($picture, 'http://gravatar.com/avatar/') === 0) {
            $user->profile->picture = $user->getGravatar();
        } elseif (!filter_var($picture, FILTER_VALIDATE_URL)) {
            $user->profile->picture = url('storage/'.$picture);
        }

        return $user;
    }

    public function register()
    {
        $data = request()->all();
        $rules = [
            'name' => ['required', 'string', 'max:255' ,'regex:/^[a-zA-Z]/'],
            'email' => ['required', 'string', 'unique:users','email', 'max:255', 'unique:users','regex:/^[a-zA-Z0-9]{0,}([.]?[a-zA-Z0-9]{1,})[@](gmail.com|hotmail.com|yahoo.com)$/'],
            'password' => ['required', 'string', 'min:8'],
            'phoneNumber' => ['required', 'string', 'min:8', 'unique:users','regex:/^(0110|0111|0112)[0-9]{7}$/'],
            'nationalId' => ['required', 'string', 'min:8', 'unique:users','regex:/^(2)[0-9]{13}$/']
        ];
        $carRules = [
            'license' => ['required','min:8','unique:cars','regex:/^[a-zA-Z0-9]{8}$/'],
            'model' => ['required','string',],
            'color' => ['required','string',],
            'userLicense' => ['required','min:8','unique:cars','regex:/^[0-9]{8}$/'],
        ];
        $validator = Validator::make($data, $rules);
        if ($validator->passes()) {
            $user = new User;
            $user->name = request('name');
            $user->email = request('email');
            $user->phoneNumber = request('phoneNumber');
            $user->nationalId = request('nationalId');
            $user->password = Hash::make(request('password'));
//            dd(request('car')['license']);
            if (request('car') != null) {
                $validator = Validator::make(request('car'), $carRules);
                if ($validator->passes()) {
                    $car = new Car;
                    $car->license = request('car')['license'];
                    $car->carModel = request('car')['model'];
                    $car->color = request('car')['color'];
                    $car->userLicense = request('car')['userLicense'];
                    $user->save();
                    $user->sendEmailVerificationNotification();
                    $car->user_id = $user->id;
                    $car->save();
                    $profile = Profile::create([
                        'user_id' => $user->id,
                        'picture' => $user->getGravatar(),
                    ]);
                    $this->content['status'] = 'done';
                    return response()->json($this->content);
                } else {
                    $this->content['status'] = 'undone';
                    $this->content['details'] = $validator->errors()->all();
                    return response()->json($this->content);
                }
            }
            $user->save();
            $user->sendEmailVerificationNotification();
            $profile = Profile::create([
                'user_id' => $user->id,
            ]);
            $this->content['status'] = 'done';
        } else {
            $this->content['status'] = 'undone';
            $this->content['details'] = $validator->errors()->all();
        }
        return response()->json($this->content);
    }
    public function details()
    {
        return response()->json(['user' => Auth::user()]);
    }







    public function destroy()
    {
        abort_unless((string) request('userId') === (string) request()->user()->id, 403);
        $user = User::find(request('userId'));
        if($user!=null){
            $user->tokens()->delete();
            $user->delete();
            $this->content['status'] = 'done';
            return response()->json($this->content);
        }else{
           $this->content['status'] = 'already deleted';
           return response()->json($this->content);
        }

    }
    public function calcUserTotalReview()
    {
        $user = User::findOrFail(request('userId'));
        $profile=$user->profile;

        $rate=$profile->rate+ request('rate');
        $numOfServices=$profile->services + 1;
        $totalReview=round($rate/$numOfServices,2);
        $profile->update([
            'rate'=>$rate,
            'services'=>$numOfServices,
            'totalReview'=>$totalReview,
        ]);

            $this->content['status']='done' ;
            return response()->json($this->content);

    }






    //new function edit user:
    public function edit()
    {
        abort_unless((string) request('user_id') === (string) request()->user()->id, 403);
        $data = request()->all();
        $user = User::findOrFail(request('user_id'));
        $rules = [
            'name' => ['required', 'string', 'max:255' ,'regex:/^[a-zA-Z]/'],
            'phoneNumber' => ['required', 'string', 'min:8','regex:/^(0110|0111|0112)[0-9]{7}$/', Rule::unique('users', 'phoneNumber')->ignore($user->id)],
            'password' => ['required', 'string', 'min:8'],


        ];
        $carRules = [
                'license' => ['required','min:8','regex:/^[a-zA-Z0-9]{8}$/', Rule::unique('cars', 'license')->ignore(optional($user->car)->id)],

                'model' => ['required','string',],
                'color' => ['required','string',],
                'userLicense' => ['required','min:8','regex:/^[0-9]{8}$/', Rule::unique('cars', 'userLicense')->ignore(optional($user->car)->id)],

        ];
        $validator = Validator::make($data, $rules);
        if ($validator->passes()) {

            if (request('car') != null) {
                $validator = Validator::make(request('car'), $carRules);
                if ($validator->passes()) {
                    $car=$user->car;
                    if($car!=null){

                        $car->update([
                            'license' => request('car')['license'],
                            'carModel' => request('car')['model'],
                            'color' => request('car')['color'],
                            'userLicense' => request('car')['userLicense'],
                        ]);

                    }else{

                        $car = $user->car()->create([
                            'license' => request('car')['license'],
                            'carModel' => request('car')['model'],
                            'color' => request('car')['color'],
                            'userLicense' => request('car')['userLicense'],

                        ]);


                    }



                } else {
                    $this->content['status'] = 'undone';
                    $this->content['details'] = $validator->errors()->all();
                    return response()->json($this->content);
                }
            }
            $user->update([
                'name'=>request('name'),
                'phoneNumber'=>request('phoneNumber'),
                'password'=>Hash::make(request('password')),
            ]);
            $this->content['status'] = 'done';
            return response()->json($this->content);
        } else {
            $this->content['status'] = 'undone';
            $this->content['details'] = $validator->errors()->all();
            return response()->json($this->content);
        }
    }



    public function send(){
        $ride = request()->user()->rides()->findOrFail(request('rideId'));
        abort_unless((string) request('userId') === (string) $ride->user_id, 403);
        event(new LocationsSent(
            request('rideId'),
            request('userId'),
            request('locationLatitude'),
            request('locationLongitude')));
     }






}
