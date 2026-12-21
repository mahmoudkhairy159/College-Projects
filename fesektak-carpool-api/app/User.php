<?php

namespace App;

use Illuminate\Contracts\Auth\MustVerifyEmail;
use Illuminate\Foundation\Auth\User as Authenticatable;
use Illuminate\Notifications\Notifiable;



class User extends Authenticatable implements MustVerifyEmail
{
    use Notifiable, \Laravel\Sanctum\HasApiTokens, \Illuminate\Database\Eloquent\Factories\HasFactory;

    /**
     * The attributes that are mass assignable.
     *
     * @var array
     */
    protected $fillable = [
        'name', 'email', 'password', 'nationalId', 'phoneNumber'
    ];

    /**
     * The attributes that should be hidden for arrays.
     *
     * @var array
     */
    protected $hidden = [
        'password', 'remember_token',
    ];

    /**
     * The attributes that should be cast to native types.
     *
     * @var array
     */
    protected $casts = [
        'email_verified_at' => 'datetime',
    ];

    protected static function newFactory()
    {
        return \Database\Factories\UserFactory::new();
    }

    public function sharesRideWith(User $other): bool
    {
        return Request::where('response', true)
            ->whereIn('user_id', [$this->id, $other->id])
            ->whereHas('ride', fn ($ride) => $ride
                ->whereIn('user_id', [$this->id, $other->id])
                ->whereColumn('rides.user_id', '<>', 'requests.user_id'))
            ->exists();
    }

    public function requests()
    {
        return $this->hasMany(Request::class);
    }
    public function rides()
    {
        return $this->hasMany(Ride::class);
    }

    public function car()
    {
        return $this->hasOne(Car::class);
    }
    public function profile()
    {
        return $this->hasOne(Profile::class);
    }
    public function getGravatar()
    {
        $hash = md5(strtolower(trim($this->attributes['email'])));
        return "https://gravatar.com/avatar/$hash";
    }
    public function hasPicture()
    {
        if (preg_match('/profilesPictures/', (string) $this->profile?->picture, $match)) {
            return true;
        } else {
            return false;
        }
    }
    public function getPicture()
    {
        return $this->profile->picture;
    }
}
