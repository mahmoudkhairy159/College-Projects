@extends('layouts.app')

@section('content')
    <div class="card card-default">
        <div class="card-header">
            {{ isset($requestt) ? "Update request" : "make request" }}
        </div>
        <div class="card-body">
        <form action="{{ isset($requestt) ? route('requests.update', $requestt->id) : route('requests.store') }}" method="POST" enctype="multipart/form-data">
                @csrf
                @if (isset($requestt))
                  @method('PUT')
                @endif
                <div class="mb-3">
                    <label for="meetpoint">meetPointLatitude:</label>
                    <input type="text" class="form-control" name="meetPointLatitude" placeholder="Enter the meetPointLatitude" value="{{ isset($requestt) ? $requestt->meetPointLatitude: ''}}">
                </div>
                <div class="mb-3">
                    <label for="meetpoint">meetPointLongitude:</label>
                    <input type="text" class="form-control" name="meetPointLongitude" placeholder="Enter the meetPointLongitude" value="{{ isset($requestt) ? $requestt->meetPointLongitude: ''}}">
                </div>
                <div class="mb-3">
                    <label for="Destination">destinationLatitude:</label>
                    <input type="text" class="form-control" name="destinationLatitude" placeholder="Enter your destinationLatitude" value="{{ isset($requestt) ? $requestt->destinationLatitude: ''}}">
                </div>
                <div class="mb-3">
                    <label for="Destination">destinationLongitude:</label>
                    <input type="text" class="form-control" name="destinationLongitude" placeholder="Enter your destinationLongitude" value="{{ isset($requestt) ? $requestt->destinationLongitude: ''}}">
                </div>
                <div class="mb-3">
                    <label for="Time">Time:</label>
                    <input type="time" class="form-control" name="time" value="{{ isset($requestt) ? $requestt->time: ''}}">
                </div>
                <div class="mb-3">
                    <label for="neededSeats">Needed seats:</label>
                    <input type="number" class="form-control" name="neededSeats" min="1" max="4" placeholder="Enter number of seats you need" value="{{ isset($requestt) ? $requestt->neededSeats: ''}}">
                </div>
                <input type="hidden" name="user_id" value="{{ Auth::user()->id }}">
                <div class="mb-3">
                    <button type="submit" class="btn btn-success">
                        {{ isset($requestt) ? "Update" : "Add" }}
                    </button>
                </div>
            </form>
        </div>
    </div>
@endsection
