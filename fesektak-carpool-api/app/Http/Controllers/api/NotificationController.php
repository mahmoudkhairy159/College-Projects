<?php
namespace App\Http\Controllers\api;
use App\User;

use App\Http\Controllers\Controller;

class NotificationController extends Controller
{
    private array $content = [];

    public function showNotifications(){
        $user= User::whereKey(request()->user()->id)->findOrFail(request('userId'));
        $this->content['notifications'] = $user->notifications;
        $user->unreadNotifications->markAsRead();
	return response()->json($this->content);
    }
    public function getUnReadNotificationsCount(){
        $user= User::whereKey(request()->user()->id)->findOrFail(request('userId'));
        $this->content['count'] = $user->unreadNotifications->count();
        return response()->json($this->content);

    }

}
