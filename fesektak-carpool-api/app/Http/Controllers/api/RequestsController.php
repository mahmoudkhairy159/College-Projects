<?php
namespace App\Http\Controllers\api;
use App\Http\Controllers\Controller;
use App\Notifications\RequestSent;
use App\Notifications\RequestCanceled;
use App\Notifications\RequestAccepted;
use App\Request;
use App\Ride;
use Illuminate\Http\Request as WebRequest;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Validator;
use App\User;

class RequestsController extends Controller
{
    private array $content = [];
    /**
     * Display a listing of the resource.
     *
     * @return \Illuminate\Http\Response
     */

    public function index()
    {
        $user = User::whereKey(request()->user()->id)->findOrFail(request('userId'));
        $this->content['requests'] =  $user->requests;
        return response()->json($this->content);
    }

    /**
     * Store a newly created resource in storage.
     *
     * @param  \Illuminate\Http\Request  $request
     * @return \Illuminate\Http\Response
     */
    public function store()
    {
        $rules = [
            'meetPointLatitude' => ['required'],
            'meetPointLongitude' => ['required'],
            'endPointLatitude' => ['required'],
            'endPointLongitude' => ['required'],
            'numberOfNeededSeats' => ['required','regex:/^[1234]$/'],
            'time' => ['required'],
            'userId' => ['required', 'exists:users,id', 'in:'.request()->user()->id]
        ];
        $validator = Validator::make( request()->all(), $rules);
        if ($validator->passes()) {
            Request::create([
            'meetPointLatitude' => request('meetPointLatitude'),
            'meetPointLongitude' => request('meetPointLongitude'),
            'destinationLatitude' => request('endPointLatitude'),
            'destinationLongitude' => request('endPointLongitude'),
            'neededSeats' => request('numberOfNeededSeats'),
            'time' => request('time'),
            'user_id' => request('userId'),
        ]);
            $this->content['status'] = 'done';
            return response()->json($this->content);
        } else {
            $this->content['status'] = 'undone';
            $this->content['details'] = $validator->errors()->all();
            return response()->json($this->content);
        }
    }

    /**
     * Update the specified resource in storage.
     *
     * @param  \Illuminate\Http\Request  $request
     * @param  \App\Request  $request
     * @return \Illuminate\Http\Response
     */
    public function update()
    {
        $rules = [
            'meetPointLatitude' => ['required'],
            'meetPointLongitude' => ['required'],
            'endPointLatitude' => ['required'],
            'endPointLongitude' => ['required'],
            'numberOfNeededSeats' => ['required','regex:/^[1234]$/'],
            'time' => ['required'],
        ];
        $validator = Validator::make( request()->all(), $rules);
        if ($validator->passes()) {
            $request=request()->user()->requests()->findOrFail(request('requestId'));
            $updated = $request->updateTrip([
            'meetPointLatitude' => request('meetPointLatitude'),
            'meetPointLongitude' =>request('meetPointLongitude'),
            'destinationLatitude' =>request('endPointLatitude'),
            'destinationLongitude' => request('endPointLongitude'),
            'neededSeats' => request('numberOfNeededSeats'),
            'time' => request('time'),
        ]);
            if (!$updated) {
                return response()->json(['status' => 'undone', 'details' => ['Cancel the booking before changing seats.']]);
            }
            $this->content['status'] = 'done';
            return response()->json($this->content);
        } else {
            $this->content['status'] = 'undone';
            $this->content['details'] = $validator->errors()->all();
            return response()->json($this->content);
        }
    }

    /**
     * Remove the specified resource from storage.
     *
     * @param  \App\Request $request
     * @return \Illuminate\Http\Response
     */
    public function destroy()
    {
        $request = request()->user()->requests()->find(request('requestId'));
        if ($request && $request->deleteTrip()) {
            $this->content['status'] = 'done';
            return response()->json($this->content);
        } else {
            $this->content['status'] = 'already deleted';
            return response()->json($this->content);
        }
    }

 public function reject()
    {
        $request = Request::whereHas('ride', fn ($query) => $query->where('user_id', request()->user()->id))->findOrFail(request('requestId'));
        if ($request->response) {
            return response()->json(['status' => 'undone']);
        }
        $request->ride_id = null;
        $request->save();
	    $this->content['status'] = 'done';
        return response()->json($this->content);
    }

    public function sendRequest()
    {
        $request= request()->user()->requests()->findOrFail(request('requestId'));
        $ride = Ride::findOrFail(request('rideId'));
        if ($request->response || $request->user_id == $ride->user_id || !$ride->available || $ride->availableSeats < $request->neededSeats) {
            return response()->json(['status' => 'unAvailable']);
        }
        $request->ride_id = $ride->id;
        $request->save();
        $request->ride->user->notify(new RequestSent($request));   //driver
        $this->content['status'] = 'done';
        return response()->json($this->content);
    }


    public function acceptRequest()
    {
        return DB::transaction(function () {
            $ride = request()->user()->rides()->lockForUpdate()->findOrFail(request('rideId'));
            $request = Request::lockForUpdate()->findOrFail(request('requestId'));
            if (!$ride->available || $request->ride_id != $ride->id || $request->response ||
                $ride->availableSeats < $request->neededSeats) {
                return response()->json(['status' => 'unAvailable']);
            }

            $request->update(['response' => true]);
            $ride->decrement('availableSeats', $request->neededSeats);
            $request->user->notify(new RequestAccepted($ride, $request->id));
            return response()->json(['status' => 'done']);
        });
    }

    public function cancelRequest()
    {
        return DB::transaction(function () {
            $user = User::whereKey(request()->user()->id)->findOrFail(request('userId'));
            $request = Request::lockForUpdate()->findOrFail(request('requestId'));
            $ride = $request->ride;
            if (!$ride || ($user->id != $request->user_id && $user->id != $ride->user_id)) {
                return response()->json(['status' => 'undone']);
            }

            $recipient = $user->id == $request->user_id ? $ride->user : $request->user;
            $recipient->notify(new RequestCanceled($request, $user));
            if ($request->response) {
                $ride->increment('availableSeats', $request->neededSeats);
            }
            $request->update(['response' => false, 'ride_id' => null]);
            return response()->json(['status' => 'done']);
        });
    }
}
