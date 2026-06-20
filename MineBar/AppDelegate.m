#import "AppDelegate.h"
#import "ViewController.h"

@interface AppDelegate ()
@property (strong) NSWindow *window;
@property (strong) ViewController *viewController;
@end

@implementation AppDelegate

- (void)applicationDidFinishLaunching:(NSNotification *)aNotification {
	// 1. Define the initial window size
	NSRect frame = NSMakeRect(0, 0, 160, 80);
	
	// 2. Create the window programmatically
	NSUInteger styleMask = NSWindowStyleMaskTitled |
						   NSWindowStyleMaskClosable |
						   NSWindowStyleMaskMiniaturizable |
						   NSWindowStyleMaskResizable;
	
	self.window = [[NSWindow alloc] initWithContentRect:frame
											  styleMask:styleMask
												backing:NSBackingStoreBuffered
												  defer:NO];
	
	[self.window setTitle:@"Mine Bar"];
	[self.window center];
	
	self.viewController = [[ViewController alloc] init];
	[self.window setNextResponder:self.viewController];
	[self.window makeKeyAndOrderFront:nil];
}

- (BOOL)applicationShouldTerminateAfterLastWindowClosed:(NSApplication *)sender {
	return YES; // Closes the app completely when you hit the red X
}

@end
