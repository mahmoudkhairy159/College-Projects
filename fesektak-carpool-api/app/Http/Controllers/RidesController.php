<?php

namespace App\Http\Controllers;
use App\Notifications\RequestAccepted;
use App\Ride;
use App\Request;
use Illuminate\Http\Request as WebRequest;
use Illuminate\Support\Facades\Auth;


class RidesController extends Controller
{
    /**
     * Display a listing of the resource.
     *
     * @return \Illuminate\Http\Response
     */
    public function index()
    {

        $rides = Ride::all()->where('user_id', Auth::user()->id);
        return view('rides.index')->with('rides', $rides);
    }

    /**
     * Show the form for creating a new resource.
     *
     * @return \Illuminate\Http\Response
     */
    public function create()
    {
        return view('rides.create');
    }

    /**
     * Store a newly created resource in storage.
     *
     * @param  \Illuminate\Http\Request  $request
     * @return \Illuminate\Http\Response
     */
    public function store(WebRequest $request)
    {
        Ride::create([
            'startPointLatitude' => floatval($request->startPointLatitude),
            'startPointLongitude' =>floatval( $request->startPointLongitude),
            'destinationLatitude' => floatval($request->destinationLatitude),
            'destinationLongitude' => floatval($request->destinationLongitude),
            'availableSeats' => $request->availableSeats,
            'time' => $request->time,
            'user_id' => Auth::id()
        ]);
        session()->flash('flashMessage', 'Ride is created successfully');
        return redirect(route('rides.index'));
    }

    /**
     * Display the specified resource.
     *
     * @param  \App\Ride  $ride
     * @return \Illuminate\Http\Response
     */
    public function show(Ride $ride)
    {
    }

    /**
     * Show the form for editing the specified resource.
     *
     * @param  \App\Ride  $ride
     * @return \Illuminate\Http\Response
     */
    public function edit($id)
    {
        $ride = Auth::user()->rides()->findOrFail($id);
        return view('rides.create', ['ride' => $ride]);
    }


    /**
     * Update the specified resource in storage.
     *
     * @param  \Illuminate\Http\Request  $request
     * @param  \App\Ride  $ride
     * @return \Illuminate\Http\Response
     */
    public function update(WebRequest $request, $id)
    {
        $ride = Auth::user()->rides()->findOrFail($id);
        $ride->update([
            'startPointLatitude' => floatval($request->startPointLatitude),
            'startPointLongitude' =>floatval( $request->startPointLongitude),
            'destinationLatitude' => floatval($request->destinationLatitude),
            'destinationLongitude' => floatval($request->destinationLongitude),
            'availableSeats' => $request->availableSeats,
            'time' => $request->time,
            'user_id' => Auth::id()
        ]);
        session()->flash('flashMessage', 'Ride is updated successfully', ['timeout' => 100]);
        return redirect(route('rides.index'));
    }

    /**
     * Remove the specified resource from storage.
     *
     * @param  \App\Ride  $ride
     * @return \Illuminate\Http\Response
     */
    public function destroy($id)
    {
        $ride = Auth::user()->rides()->findOrFail($id);
        $ride->delete();
        session()->flash('flashMessage', 'Ride is deleted successfully', ['timeout' => 100]);
        return redirect(route('rides.index'));
    }

    public function viewSentRequests($id)
    {
        $ride = Auth::user()->rides()->findOrFail($id);
        $requests = $ride->requests->where('neededSeats', '<=', $ride->availableSeats)->where('response', false);
        return view('rides.viewSentRequests')->with('requests', $requests)->with('ride', $ride);
    }




    public function acceptRequest($request_id, $ride_id)
    {
        $requestt = Request::findOrFail($request_id);
        $ride = Auth::user()->rides()->findOrFail($ride_id);
        if ($ride->available && $requestt->ride_id == $ride->id && $ride->availableSeats >= $requestt->neededSeats && !$requestt->response) {
            $requestt->update([
                'response' => true,
                'ride_id' => $ride->id,
            ]);
            $ride->update([
                'availableSeats' => $ride->availableSeats - $requestt->neededSeats,
            ]);
            $requestt->user->notify(new RequestAccepted($ride, $requestt->id));   //driver
            session()->flash('flashMessage', 'Request is accepted successfully', ['timeout' => 100]);
        } else {
            session()->flash('flashMessage', 'Request unavailable or not enough seats.');
        }

        return $this->viewSentRequests($ride->id);
    }
}
