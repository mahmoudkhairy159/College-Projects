#import "AppDelegate.h"
#import "GeneratedPluginRegistrant.h"
#import "GoogleMaps/GoogleMaps.h"

@implementation AppDelegate

- (BOOL)application:(UIApplication *)application
    didFinishLaunchingWithOptions:(NSDictionary *)launchOptions {
  [GeneratedPluginRegistrant registerWithRegistry:self];

  // TODO: Add your API key
  [GMSServices provideAPIKey: @"YOUR_GOOGLE_MAPS_API_KEY"];

  return [super application:application didFinishLaunchingWithOptions:launchOptions];
}

@end