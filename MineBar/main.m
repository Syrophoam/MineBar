#import <Cocoa/Cocoa.h>
#import "AppDelegate.h" // Make sure to import your delegate!

int main(int argc, const char * argv[]) {
	@autoreleasepool {
		// 1. Initialize the shared application instance
		NSApplication *app = [NSApplication sharedApplication];
		
		// 2. Explicitly instantiate your AppDelegate and assign it
		AppDelegate *delegate = [[AppDelegate alloc] init];
		app.delegate = delegate;
		
		// 3. Start the execution loop
		return NSApplicationMain(argc, argv);
	}
}
