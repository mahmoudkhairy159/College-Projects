<?php

namespace App;

use Illuminate\Database\Eloquent\Model;
use App\User;
use App\Ride;

class Request extends Model
{
    protected $casts = ['response' => 'boolean', 'neededSeats' => 'integer'];
    protected $fillable=['meetPointLatitude','meetPointLongitude','destinationLatitude','destinationLongitude','neededSeats','time','response','user_id','ride_id'];
    public function updateTrip(array $changes): bool
    {
        return $this->getConnection()->transaction(function () use ($changes) {
            $request = self::lockForUpdate()->findOrFail($this->id);
            if ($request->response && $request->neededSeats !== (int) $changes['neededSeats']) {
                return false;
            }
            return $request->update($changes);
        });
    }

    public function deleteTrip(): bool
    {
        return $this->getConnection()->transaction(function () {
            $request = self::lockForUpdate()->find($this->id);
            if (!$request) {
                return false;
            }
            if ($request->response) {
                $request->ride()->increment('availableSeats', $request->neededSeats);
            }
            return $request->delete();
        });
    }

    public function user()
    {
        return $this->belongsTo(User::class);
    }
    public function ride()
    {
        return $this->belongsTo(Ride::class);
    }


}
