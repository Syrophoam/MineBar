//
//  ViewController.m
//  gameTest
//
//  Created by syro Fullerton on 03/01/2025.
//

#import "ViewController.h"
#import "CustomView.h"

static NSTouchBarItemIdentifier WindowControllerLabelIdentifier = @"com.TouchBarCatalog.windowController.label";
static NSToolbarIdentifier toolBarIdentifier = @"com.ToolBarCatalog.windowController.label";

@interface ViewController () <NSTouchBarDelegate>

@property (strong) NSCustomTouchBarItem *customViewItem;

@property NSInteger selection;
@property NSInteger oldSelection;
@property id trackingTouchIdentity;

@end

@implementation ViewController

- (void)viewDidLoad {
	[super viewDidLoad];
	[self.view.window makeFirstResponder:self.view];

		
		// Explicitly toggle the touchbar to force AppKit to rebuild it
		[self setTouchBar:nil];
}


- (NSTouchBar *)makeTouchBar
{
	
	NSTouchBar *bar = [[NSTouchBar alloc] init];
	bar.delegate = self;
	
	bar.defaultItemIdentifiers =
		@[WindowControllerLabelIdentifier, NSTouchBarItemIdentifierOtherItemsProxy];
	
	return bar;
}


- (nullable NSTouchBarItem *)touchBar:(NSTouchBar *)touchBar
				makeItemForIdentifier:(NSTouchBarItemIdentifier)identifier
{
	CustomView* customView = nil;
	
	_customViewItem = [[NSCustomTouchBarItem alloc] initWithIdentifier:WindowControllerLabelIdentifier];


	customView = [[CustomView alloc] initWithFrame:NSZeroRect];
	
	customView.wantsLayer = true;
	customView.layer.backgroundColor = [NSColor systemBlueColor].CGColor;
	
	customView.allowedTouchTypes = NSTouchTypeMaskDirect;
	
	self.customViewItem.view = customView;
	
	return self.customViewItem;
}

@end
