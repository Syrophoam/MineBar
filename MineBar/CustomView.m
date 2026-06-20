//
//  Customview.m
//  gameTest
//
//  Created by syro Fullerton on 03/01/2025.
//

#include "CustomView.h"
#import <CoreText/CoreText.h>
#define NUMTILES 23

@interface CustomView ()

@property NSInteger selection;
@property NSInteger oldSelection;
@property id trackingTouchIdentity;

@end

@implementation CustomView


enum{
	tile_covered,
	tile_tempEmpty, // when hovering
	tile_uncovered,
	tile_mine,
	tile_flag
};

enum{
	finger_none,
	finger_down,
	finger_moved,
	finger_released,
};

struct Finger{
	int state;
	float position;
	float lastPosition;
} finger;

struct Tile{
	int numMines;
	int state;
	bool isMine;
} tiles[NUMTILES];

bool flagButtonSelected = false;
bool flagButtonHover = false;
bool resetButtonSelected = false;

int numMines = 6;
int numFlags = 0;

int flagButtonPos = 685 - 4 - 26;
int resetButtonPos = 685 - 4 - 22 - 35;

int lastSelectedTile = -1;

bool needsInit = true;
bool didLose = false;
bool didWin = true;

CGImageRef smileImg;
CGImageRef smilePressImg;
CGImageRef coolImg;
CGImageRef flagImg;
CGImageRef flag_pressedImg;
CGImageRef mineImg;
CGImageRef ripImg;
CGImageRef mine_1Img;
CGImageRef mine_2Img;
CGImageRef tile_uncoveredImg;
CGImageRef tile_coveredImg;
CGImageRef scoreImg[10];



- (void)touchesBeganWithEvent:(NSEvent *)event
{
	
	
	if (self.trackingTouchIdentity == nil)
	{
		NSSet<NSTouch *> *touches = [event touchesMatchingPhase:NSTouchPhaseBegan inView:self];
		// Note: Touches may contain zero, one, or more touches.
		
		NSTouch *touch = touches.anyObject;
		
		if (touch != nil)
		{
			if (touch.type == NSTouchTypeDirect)
			{
				_trackingTouchIdentity = touch.identity;
				
				_oldSelection = self.selection;
				
				NSPoint location = [touch locationInView:self];
				finger.state = finger_down;
				finger.position = location.x;
				finger.lastPosition = finger.position;
				[self update];
			}
		}
	}
	
	[super touchesBeganWithEvent:event];
}



- (void)touchesMovedWithEvent:(NSEvent *)event
{
	if (self.trackingTouchIdentity)
	{
		for (NSTouch *touch in [event touchesMatchingPhase:NSTouchPhaseMoved inView:self])
		{
			if (touch.type == NSTouchTypeDirect && [_trackingTouchIdentity isEqual:touch.identity])
			{
				NSPoint location = [touch locationInView:self];
				finger.state = finger_down; // finger_moved ?
				finger.lastPosition = finger.position;
				finger.position = location.x;
				[self update];
				break;
			}
		}
	}
	[super touchesMovedWithEvent:event];
}

- (void)touchesEndedWithEvent:(NSEvent *)event
{
	if (self.trackingTouchIdentity)
	{
		for (NSTouch *touch in [event touchesMatchingPhase:NSTouchPhaseEnded inView:self])
		{
			if (touch.type == NSTouchTypeDirect && [_trackingTouchIdentity isEqual:touch.identity])
			{
				// Finshed tracking successfully.
				_trackingTouchIdentity = nil;
				
				NSPoint location = [touch locationInView:self];
				finger.state = finger_released;
				finger.lastPosition = finger.position;
				finger.position = location.x;
				[self update];
				break;
			}
		}
	}
	
	[super touchesEndedWithEvent:event];
}

- (void)touchesCancelledWithEvent:(NSEvent *)event
{
	if (self.trackingTouchIdentity)
	{
		for (NSTouch *touch in [event touchesMatchingPhase:NSTouchPhaseMoved inView:self])
		{
			if (touch.type == NSTouchTypeDirect && [self.trackingTouchIdentity isEqual:touch.identity])
			{
				_trackingTouchIdentity = nil;
				
				self.selection = self.oldSelection;
				
				NSPoint location = [touch locationInView:self];
				finger.state = finger_none;
				finger.lastPosition = finger.position;
				finger.position = location.x;
				[self update];
				
			}
		}
	}
	
	
	[super touchesCancelledWithEvent:event];
}

- (void)drawRect:(NSRect)dirtyRect{
	
	if(needsInit){
		needsInit = false;
		
		NSString *coolPath = [[NSBundle mainBundle] pathForResource:@"smiley_cool" ofType:@"png"];
		CGDataProviderRef coolProv = CGDataProviderCreateWithFilename([coolPath UTF8String]);
		coolImg = CGImageCreateWithPNGDataProvider(coolProv, NULL, false, kCGRenderingIntentDefault);
		
		NSString *smilePath = [[NSBundle mainBundle] pathForResource:@"smiley" ofType:@"png"];
		CGDataProviderRef smileProv = CGDataProviderCreateWithFilename([smilePath UTF8String]);
		smileImg = CGImageCreateWithPNGDataProvider(smileProv, NULL, false, kCGRenderingIntentDefault);
		
		NSString *smilePressPath = [[NSBundle mainBundle] pathForResource:@"smiley_pressed" ofType:@"png"];
		CGDataProviderRef smilePressProv = CGDataProviderCreateWithFilename([smilePressPath UTF8String]);
		smilePressImg = CGImageCreateWithPNGDataProvider(smilePressProv, NULL, false, kCGRenderingIntentDefault);
		
		NSString *ripPath = [[NSBundle mainBundle] pathForResource:@"smiley_rip" ofType:@"png"];
		CGDataProviderRef ripProv = CGDataProviderCreateWithFilename([ripPath UTF8String]);
		ripImg = CGImageCreateWithPNGDataProvider(ripProv, NULL, false, kCGRenderingIntentDefault);
		
		NSString *flagPath = [[NSBundle mainBundle] pathForResource:@"flag" ofType:@"png"];
		CGDataProviderRef flagProv = CGDataProviderCreateWithFilename([flagPath UTF8String]);
		flagImg = CGImageCreateWithPNGDataProvider(flagProv, NULL, false, kCGRenderingIntentDefault);
		
		NSString *flagPressPath = [[NSBundle mainBundle] pathForResource:@"flag_pressed" ofType:@"png"];
		CGDataProviderRef flagPressProv = CGDataProviderCreateWithFilename([flagPressPath UTF8String]);
		flag_pressedImg = CGImageCreateWithPNGDataProvider(flagPressProv, NULL, false, kCGRenderingIntentDefault);
		
		NSString *minePath = [[NSBundle mainBundle] pathForResource:@"bomb" ofType:@"png"];
		CGDataProviderRef mineProv = CGDataProviderCreateWithFilename([minePath UTF8String]);
		mineImg = CGImageCreateWithPNGDataProvider(mineProv, NULL, false, kCGRenderingIntentDefault);
		
		NSString *mine_1Path = [[NSBundle mainBundle] pathForResource:@"mine_1" ofType:@"png"];
		CGDataProviderRef mine_1Prov = CGDataProviderCreateWithFilename([mine_1Path UTF8String]);
		mine_1Img = CGImageCreateWithPNGDataProvider(mine_1Prov, NULL, false, kCGRenderingIntentDefault);
		
		NSString *mine_2Path = [[NSBundle mainBundle] pathForResource:@"mine_2" ofType:@"png"];
		CGDataProviderRef mine_2Prov = CGDataProviderCreateWithFilename([mine_2Path UTF8String]);
		mine_2Img = CGImageCreateWithPNGDataProvider(mine_2Prov, NULL, false, kCGRenderingIntentDefault);
		
		NSString *tile_uncovPath = [[NSBundle mainBundle] pathForResource:@"mine_unmarked" ofType:@"png"];
		CGDataProviderRef tile_uncovProv = CGDataProviderCreateWithFilename([tile_uncovPath UTF8String]);
		tile_coveredImg = CGImageCreateWithPNGDataProvider(tile_uncovProv, NULL, false, kCGRenderingIntentDefault);
		
		NSString *tile_covPath = [[NSBundle mainBundle] pathForResource:@"mine_pressed" ofType:@"png"];
		CGDataProviderRef tile_covProv = CGDataProviderCreateWithFilename([tile_covPath UTF8String]);
		tile_uncoveredImg = CGImageCreateWithPNGDataProvider(tile_covProv, NULL, false, kCGRenderingIntentDefault);
		
		
		for (int i = 0; i < 10; i++) {
			
			NSString *scoreName = [NSString stringWithFormat:@"score_%i", i];
			NSString *scorePath = [[NSBundle mainBundle] pathForResource:scoreName ofType:@"png"];
			
			CGDataProviderRef scoreProv = CGDataProviderCreateWithFilename([scorePath UTF8String]);
			scoreImg[i] = CGImageCreateWithPNGDataProvider(scoreProv, NULL, false, kCGRenderingIntentDefault);
		}
		
		[self initMines];
	}
	
	CGContextRef context = [[NSGraphicsContext currentContext] CGContext];
	
	[self drawBackground:context];
	for (int i = 0; i < NUMTILES; i++) {
		[self drawTile:i context:context];
	}
	
	
}

-(void) dealloc{
	
}

-(bool) fingerOverResetButton{
	return (finger.position >= resetButtonPos) && (finger.position <= resetButtonPos + 26);
}
-(bool) fingerOverFlagButton{
	return (finger.position >= flagButtonPos) && (finger.position <= flagButtonPos + 26);
}

-   (void)update{
	
	if(didLose || didWin){
		if((finger.state == finger_down) && [self fingerOverResetButton]){
			resetButtonSelected = true;
			[self initMines];
		}
		[self setNeedsDisplay:YES];
		return;
	}
	
	for(int i = 0; i < NUMTILES; i++){
		if(tiles[i].state == tile_tempEmpty){
			tiles[i].state = tile_covered;
		}
	}
	
	if(finger.state == finger_down){
		resetButtonSelected = [self fingerOverResetButton];
		if(resetButtonSelected){
			[self initMines];
		}
		flagButtonHover = [self fingerOverFlagButton];
		
		int tileIndex = finger.position / 26;
		tileIndex = (tileIndex > NUMTILES) ? -1 : tileIndex;
		if(tileIndex > -1){
			if(tiles[tileIndex].state == tile_covered){
				tiles[tileIndex].state = tile_tempEmpty;
			}
		}
	}
	
	if(finger.state == finger_released){
		resetButtonSelected = false;
		flagButtonHover = false;
		if([self fingerOverFlagButton]){
			flagButtonSelected = !flagButtonSelected;
		}
		
		
		int tileIndex = finger.position / 26;
		tileIndex = (tileIndex >= NUMTILES) ? -1 : tileIndex;
		if(tileIndex > -1){
			
			if(flagButtonSelected){
				if(tiles[tileIndex].state == tile_flag){
					tiles[tileIndex].state = tile_covered;
					numFlags--;
				}else if(tiles[tileIndex].state == tile_covered){
					
					tiles[tileIndex].state = tile_flag;
					numFlags++;
				}
				
				
			}else if(tiles[tileIndex].isMine){
				
				if(tiles[tileIndex].state != tile_flag){
					tiles[tileIndex].state = tile_mine;
					didLose = true;
					[self setNeedsDisplay:YES];
					return;
				}
			}else{
				[self recurseUncover:tileIndex];
			}
			didWin = true;
			for (int i = 0; i < NUMTILES; i++) {
				if(tiles[i].state == tile_covered){
					didWin = false;
				}
			}
//			if(didWin && (numFlags == numMines)){
//				NSLog(@"WON");
//			}
			
		}
		
		
	}
	
	
	[self setNeedsDisplay:YES];

}

- (void)initMines{
	
	srand((unsigned int)time(NULL));
	lastSelectedTile = -1;
	numFlags = 0;
	didLose = false;
	didWin = false;
	
	for(int i = 0; i < NUMTILES; i++){
		tiles[i].isMine = false;
	}
	
	int minesNeeded = numMines;
	while(minesNeeded){
		int minePos = rand() % NUMTILES;
		
		if(!tiles[minePos].isMine){
			tiles[minePos].isMine = true;
			minesNeeded--;
		}
	}
	
	for (int i = 0; i < NUMTILES; i++) {
		tiles[i].state = tile_covered;
		int lastTile = i ? i - 1 : NUMTILES - 1;
		int nextTile = (i == (NUMTILES - 1)) ? 0 : i + 1;
		tiles[i].numMines = tiles[lastTile].isMine + tiles[nextTile].isMine;
		
	}
	
}


-   (void)drawBackground:(CGContextRef)context{
	
	NSRect rect = NSMakeRect(0, 0, 685, 30);
	
	CGContextSetRGBFillColor(context, .8f, .8f, .8f, 1.f);
	CGContextFillRect(context, rect);
	
	NSRect rect2 = NSMakeRect(2, 2, 680, 26);
	
	CGContextSetRGBFillColor(context, .6f, .6f, .6f, 1.f);
	CGContextFillRect(context, rect2);
	
	if(flagButtonSelected || flagButtonHover){
		CGContextDrawImage(context, NSMakeRect(flagButtonPos, 2, 26, 26), flag_pressedImg);
	}else{
		CGContextDrawImage(context, NSMakeRect(flagButtonPos, 2, 26, 26), flagImg);
	}

	NSRect smileyRect = NSMakeRect(resetButtonPos, 2, 26, 26);
	if(resetButtonSelected){
		CGContextDrawImage(context, smileyRect, smilePressImg);
	}else{
		CGContextDrawImage(context, smileyRect, smileImg);
	}
	
	if(didWin){
		CGContextDrawImage(context, smileyRect, coolImg);
	}
	if(didLose){
		CGContextDrawImage(context, smileyRect, ripImg);
	}
	
	int score = numMines - numFlags;
	score = (score < 0) ? 0 : (score > 9) ? 9 : score;
	
	NSRect mineDisplay = NSMakeRect(685 - 80, 4, 13, 23);
	CGContextDrawImage(context, mineDisplay, scoreImg[score]);
	
}

-   (void)draw1:(CGContextRef)context at:(int)pos{
	CGContextDrawImage(context, NSMakeRect(pos + 2, 2, 26, 26), mine_1Img);
}

-   (void)draw2:(CGContextRef)context at:(int)pos{
	CGContextDrawImage(context, NSMakeRect(pos + 2, 2, 26, 26), mine_2Img);
}

-   (void)drawFlag:(CGContextRef)context at:(int)pos{
	CGContextDrawImage(context, NSMakeRect(pos + 2, 2, 26, 26), flagImg);
}


-   (void)drawEmptyTile:(CGContextRef)context at:(int)pos {
	CGContextDrawImage(context, NSMakeRect(pos + 2, 2, 26, 26), tile_coveredImg);
}

- (void)drawDownTile:(CGContextRef)context at:(int)pos{
	CGContextDrawImage(context, NSMakeRect(pos + 2, 2, 26, 26), tile_uncoveredImg);
}

-   (void)drawMine:(CGContextRef)context at:(int)pos{
	
	CGContextDrawImage(context, NSMakeRect(pos + 2, 2, 26, 26), mineImg);
	
}

-   (void)  drawTile:(int)index context:(CGContextRef)context {
	
	int position = index * 26;
	switch (tiles[index].state) {
		case tile_covered:{
			[self drawEmptyTile:context at:position];
			break;
		}
			
		case tile_tempEmpty:{
			[self drawDownTile:context at:position];
			
			break;
		}
		case tile_uncovered:{
			
			if(tiles[index].numMines == 0){
				// draw nothing
			}else if(tiles[index].numMines == 1){
				[self draw1:context at:position];
			}else if(tiles[index].numMines == 2){
				[self draw2:context at:position];
			}
			
			break;
		}
		case tile_mine:{
			[self drawMine:context at:position];
			break;
		}
		case tile_flag:{
			[self drawFlag:context at:position];
			break;
		}
			
		default:
			break;
	}
	
	
	
}


-   (void)recurseUncover:(int)tileIndex{
	
	
	
	tiles[tileIndex].state = tile_uncovered;
	if(tiles[tileIndex].numMines > 0){
		return;
	}
	
	int nextTile = tileIndex;
	while (tiles[nextTile].numMines == 0) {
		nextTile++;
		if(nextTile == NUMTILES)
			nextTile = 0;
		if(tiles[nextTile].state == tile_flag){
			break;
		}
		tiles[nextTile].state = tile_uncovered;
	}
	int lastTile = tileIndex;
	while(tiles[lastTile].numMines == 0){
		lastTile--;
		if(lastTile == -1)
			lastTile = NUMTILES - 1;
		if(tiles[lastTile].state == tile_flag){
			break;
		}
		tiles[lastTile].state = tile_uncovered;
	}
	
	
}

-   (void)viewMines{
	
	
}

-   (void)winSmile:(CGContextRef)context {
	
	NSRect faceBound = NSMakeRect((685.f / 2.f) - 2, 2, 26, 26);
	CGMutablePathRef face = CGPathCreateMutable();
	CGPathAddEllipseInRect(face, NULL, faceBound);
	
	CGContextSetRGBFillColor(context, 1.f, 1.f, 0.f, 1.f);
	CGContextAddPath(context, face);
	CGContextDrawPath(context, kCGPathFill);
	
	NSRect ELB = NSMakeRect((685.f / 2.f) + 3, 14, 6, 6);
	CGMutablePathRef EL = CGPathCreateMutable();
	CGPathAddEllipseInRect(EL, NULL, ELB);
	
	CGContextSetRGBFillColor(context, 0.f, 0.f, 0.f, 1.f);
	CGContextAddPath(context, EL);
	
	NSRect ERB = NSMakeRect((685.f / 2.f) + 13, 14, 6, 6);
	CGMutablePathRef ER = CGPathCreateMutable();
	CGPathAddEllipseInRect(ER, NULL, ERB);
	
	CGContextSetRGBFillColor(context, 0.f, 0.f, 0.f, 1.f);
	CGContextAddPath(context, ER);
	
	CGMutablePathRef smile = CGPathCreateMutable();
	CGContextDrawPath(context, kCGPathFill);
	
	CGPathAddArc(smile, NULL, (685.f / 2.f) + 11, 10, 5, 0, M_PI, true);
	CGContextSetRGBStrokeColor(context, 0.f, 0.f, 0.f, 1.f);
	CGContextAddPath(context, smile);
	CGContextSetLineWidth(context, 2.);
	CGContextDrawPath(context, kCGPathStroke);
	
}



@end


