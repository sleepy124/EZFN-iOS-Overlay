#import <UIKit/UIKit.h>
#import <QuartzCore/QuartzCore.h>

// Replace this only after confirming the intended app bundle identifier.
static NSString * const EZFNTargetBundleIdentifier = @"REPLACE_WITH_CONFIRMED_BUNDLE_ID";

@interface EZFNOverlayView : UIView
@property (nonatomic, strong) UIView *menu;
@property (nonatomic, strong) CAShapeLayer *fovLayer;
@property (nonatomic, strong) CAShapeLayer *crosshairLayer;
@property (nonatomic, strong) UILabel *statusLabel;
@property (nonatomic, strong) UILabel *radiusLabel;
@property (nonatomic, strong) CADisplayLink *displayLink;
@property (nonatomic, assign) CFTimeInterval fpsWindowStart;
@property (nonatomic, assign) NSInteger fpsFrameCount;
@property (nonatomic, assign) CGFloat fovRadius;
@property (nonatomic, assign) BOOL menuVisible;
@property (nonatomic, assign) BOOL fovVisible;
@property (nonatomic, assign) BOOL crosshairVisible;
@end

@implementation EZFNOverlayView

- (instancetype)initWithFrame:(CGRect)frame {
    self = [super initWithFrame:frame];
    if (!self) return nil;

    self.backgroundColor = UIColor.clearColor;
    self.userInteractionEnabled = YES;
    self.menuVisible = YES;
    self.fovVisible = YES;
    self.crosshairVisible = YES;
    self.fovRadius = 110.0;

    _fovLayer = [CAShapeLayer layer];
    _fovLayer.fillColor = UIColor.clearColor.CGColor;
    _fovLayer.strokeColor = [UIColor colorWithRed:1.0 green:0.16 blue:0.22 alpha:0.85].CGColor;
    _fovLayer.lineWidth = 2.0;
    [self.layer addSublayer:_fovLayer];

    _crosshairLayer = [CAShapeLayer layer];
    _crosshairLayer.fillColor = UIColor.clearColor.CGColor;
    _crosshairLayer.strokeColor = UIColor.whiteColor.CGColor;
    _crosshairLayer.lineWidth = 2.0;
    [self.layer addSublayer:_crosshairLayer];

    [self buildMenu];
    self.fpsWindowStart = CACurrentMediaTime();
    self.displayLink = [CADisplayLink displayLinkWithTarget:self selector:@selector(updateOverlayFPS:)];
    [self.displayLink addToRunLoop:NSRunLoop.mainRunLoop forMode:NSRunLoopCommonModes];
    [self setNeedsLayout];
    return self;
}

- (UIButton *)buttonWithTitle:(NSString *)title action:(SEL)action frame:(CGRect)frame {
    UIButton *button = [UIButton buttonWithType:UIButtonTypeSystem];
    button.frame = frame;
    [button setTitle:title forState:UIControlStateNormal];
    [button setTitleColor:UIColor.whiteColor forState:UIControlStateNormal];
    button.backgroundColor = [UIColor colorWithWhite:1 alpha:0.10];
    button.layer.cornerRadius = 8.0;
    button.titleLabel.font = [UIFont systemFontOfSize:13 weight:UIFontWeightSemibold];
    [button addTarget:self action:action forControlEvents:UIControlEventTouchUpInside];
    return button;
}

- (void)buildMenu {
    CGFloat width = 210.0;
    _menu = [[UIView alloc] initWithFrame:CGRectMake(18, 110, width, 246)];
    _menu.backgroundColor = [UIColor colorWithRed:0.10 green:0.06 blue:0.08 alpha:0.94];
    _menu.layer.cornerRadius = 14.0;
    _menu.layer.borderWidth = 1.0;
    _menu.layer.borderColor = [UIColor colorWithRed:1 green:0.16 blue:0.22 alpha:0.9].CGColor;
    _menu.clipsToBounds = YES;

    UILabel *title = [[UILabel alloc] initWithFrame:CGRectMake(12, 8, width - 24, 24)];
    title.text = @"EZFN  •  VISUAL TOOLS";
    title.textColor = [UIColor colorWithRed:1 green:0.30 blue:0.34 alpha:1];
    title.font = [UIFont systemFontOfSize:13 weight:UIFontWeightBold];
    title.userInteractionEnabled = YES;
    [_menu addSubview:title];

    [_menu addSubview:[self buttonWithTitle:@"Toggle FOV circle" action:@selector(toggleFOV) frame:CGRectMake(10, 40, width - 20, 30)]];
    [_menu addSubview:[self buttonWithTitle:@"Toggle crosshair" action:@selector(toggleCrosshair) frame:CGRectMake(10, 76, width - 20, 30)]];

    _radiusLabel = [[UILabel alloc] initWithFrame:CGRectMake(12, 112, width - 24, 18)];
    _radiusLabel.text = @"FOV size: 110";
    _radiusLabel.textColor = UIColor.whiteColor;
    _radiusLabel.font = [UIFont systemFontOfSize:11 weight:UIFontWeightMedium];
    [_menu addSubview:_radiusLabel];

    UISlider *radiusSlider = [[UISlider alloc] initWithFrame:CGRectMake(10, 132, width - 20, 24)];
    radiusSlider.minimumValue = 40.0;
    radiusSlider.maximumValue = 240.0;
    radiusSlider.value = self.fovRadius;
    radiusSlider.tintColor = [UIColor colorWithRed:1 green:0.16 blue:0.22 alpha:1];
    [radiusSlider addTarget:self action:@selector(radiusChanged:) forControlEvents:UIControlEventValueChanged];
    [_menu addSubview:radiusSlider];

    [_menu addSubview:[self buttonWithTitle:@"Training: ready" action:@selector(trainingPressed) frame:CGRectMake(10, 164, width - 20, 30)]];
    [_menu addSubview:[self buttonWithTitle:@"Hide menu" action:@selector(hideMenu) frame:CGRectMake(10, 200, width - 20, 30)]];

    // Attach dragging only to the title strip so taps on menu buttons and the slider remain reliable.
    UIPanGestureRecognizer *pan = [[UIPanGestureRecognizer alloc] initWithTarget:self action:@selector(dragMenu:)];
    pan.cancelsTouchesInView = NO;
    [title addGestureRecognizer:pan];
    [self addSubview:_menu];

    _statusLabel = [[UILabel alloc] initWithFrame:CGRectMake(12, CGRectGetMaxY(_menu.frame) + 8, 220, 22)];
    _statusLabel.text = @"Offline visual practice tools";
    _statusLabel.textColor = UIColor.whiteColor;
    _statusLabel.font = [UIFont systemFontOfSize:11 weight:UIFontWeightMedium];
    [self addSubview:_statusLabel];
}

// Let touches pass through the transparent overlay except where controls exist.
- (UIView *)hitTest:(CGPoint)point withEvent:(UIEvent *)event {
    UIView *hit = [super hitTest:point withEvent:event];
    return (hit == self) ? nil : hit;
}

- (void)layoutSubviews {
    [super layoutSubviews];
    CGPoint center = CGPointMake(CGRectGetMidX(self.bounds), CGRectGetMidY(self.bounds));
    CGFloat radius = self.fovRadius;
    self.fovLayer.path = [UIBezierPath bezierPathWithOvalInRect:CGRectMake(center.x - radius, center.y - radius, radius * 2, radius * 2)].CGPath;

    UIBezierPath *cross = [UIBezierPath bezierPath];
    [cross moveToPoint:CGPointMake(center.x - 12, center.y)];
    [cross addLineToPoint:CGPointMake(center.x + 12, center.y)];
    [cross moveToPoint:CGPointMake(center.x, center.y - 12)];
    [cross addLineToPoint:CGPointMake(center.x, center.y + 12)];
    self.crosshairLayer.path = cross.CGPath;
}

- (void)updateOverlayFPS:(CADisplayLink *)displayLink {
    self.fpsFrameCount += 1;
    CFTimeInterval now = CACurrentMediaTime();
    CFTimeInterval elapsed = now - self.fpsWindowStart;
    if (elapsed < 1.0) return;

    NSInteger fps = (NSInteger)round((double)self.fpsFrameCount / elapsed);
    self.statusLabel.text = [NSString stringWithFormat:@"Overlay refresh: %ld FPS", (long)fps];
    self.fpsFrameCount = 0;
    self.fpsWindowStart = now;
}

- (void)radiusChanged:(UISlider *)slider {
    self.fovRadius = slider.value;
    self.radiusLabel.text = [NSString stringWithFormat:@"FOV size: %d", (int)roundf(self.fovRadius)];
    [self setNeedsLayout];
}

- (void)toggleFOV {
    self.fovVisible = !self.fovVisible;
    self.fovLayer.hidden = !self.fovVisible;
}

- (void)toggleCrosshair {
    self.crosshairVisible = !self.crosshairVisible;
    self.crosshairLayer.hidden = !self.crosshairVisible;
}

- (void)trainingPressed {
    self.statusLabel.text = @"Offline practice UI • no game input";
}

- (void)hideMenu {
    self.menu.hidden = YES;
    self.statusLabel.hidden = YES;
    self.menuVisible = NO;
    UIButton *show = [self buttonWithTitle:@"EZFN MENU" action:@selector(showMenu) frame:CGRectMake(18, 110, 110, 34)];
    show.tag = 61023;
    [self addSubview:show];
}

- (void)showMenu {
    UIView *show = [self viewWithTag:61023];
    [show removeFromSuperview];
    self.menu.hidden = NO;
    self.statusLabel.hidden = NO;
    self.menuVisible = YES;
}

- (void)dragMenu:(UIPanGestureRecognizer *)gesture {
    CGPoint translation = [gesture translationInView:self];
    CGPoint center = self.menu.center;
    center.x += translation.x;
    center.y += translation.y;
    CGFloat halfW = CGRectGetWidth(self.menu.bounds) / 2.0;
    CGFloat halfH = CGRectGetHeight(self.menu.bounds) / 2.0;
    center.x = MIN(MAX(center.x, halfW), CGRectGetWidth(self.bounds) - halfW);
    center.y = MIN(MAX(center.y, halfH), CGRectGetHeight(self.bounds) - halfH);
    self.menu.center = center;
    self.statusLabel.frame = CGRectMake(CGRectGetMinX(self.menu.frame) + 12, CGRectGetMaxY(self.menu.frame) + 8, 220, 22);
    [gesture setTranslation:CGPointZero inView:self];
}

@end

%hook UIApplication

- (void)applicationDidBecomeActive:(UIApplication *)application {
    %orig;
    NSString *runningBundleIdentifier = NSBundle.mainBundle.bundleIdentifier;
    if (EZFNTargetBundleIdentifier.length == 0 ||
        [EZFNTargetBundleIdentifier isEqualToString:@"REPLACE_WITH_CONFIRMED_BUNDLE_ID"] ||
        ![runningBundleIdentifier isEqualToString:EZFNTargetBundleIdentifier]) {
        return;
    }
    dispatch_async(dispatch_get_main_queue(), ^{
        UIWindow *window = nil;
        for (UIWindow *candidate in application.windows) {
            if (candidate.isKeyWindow) {
                window = candidate;
                break;
            }
        }
        if (!window) window = application.windows.firstObject;
        if (!window) return;

        UIView *existing = [window viewWithTag:61024];
        if (existing) return;

        EZFNOverlayView *overlay = [[EZFNOverlayView alloc] initWithFrame:window.bounds];
        overlay.tag = 61024;
        overlay.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;
        overlay.backgroundColor = UIColor.clearColor;
        [window addSubview:overlay];
        [window bringSubviewToFront:overlay];
    });
}

%end
