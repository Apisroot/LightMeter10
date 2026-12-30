#import <UIKit/UIKit.h>
#import <AVFoundation/AVFoundation.h>

@interface ViewController : UIViewController
@property (nonatomic, strong) AVCaptureSession *session;
@property (nonatomic, strong) AVCaptureDevice *device;
@property (nonatomic, strong) UILabel *shutterLabel;
@property (nonatomic, strong) UILabel *evLabel;
@property (nonatomic, strong) UISegmentedControl *isoControl;
@property (nonatomic, strong) UISegmentedControl *apertureControl;
@property (nonatomic, strong) NSTimer *timer;
@property (nonatomic, strong) NSArray *isos;
@property (nonatomic, strong) NSArray *apertures;
@end

@implementation ViewController
- (void)viewDidLoad {
    [super viewDidLoad];
    self.view.backgroundColor = [UIColor blackColor];
    self.isos = @[@50, @100, @200, @400, @800, @1600, @3200];
    self.apertures = @[@1.4, @2.0, @2.8, @4.0, @5.6, @8.0, @11.0, @16.0];

    self.session = [[AVCaptureSession alloc] init];
    self.session.sessionPreset = AVCaptureSessionPresetPhoto;
    self.device = [AVCaptureDevice defaultDeviceWithMediaType:AVMediaTypeVideo];
    AVCaptureDeviceInput *input = [AVCaptureDeviceInput deviceInputWithDevice:self.device error:nil];
    if (input && [self.session canAddInput:input]) [self.session addInput:input];

    AVCaptureVideoPreviewLayer *preview = [AVCaptureVideoPreviewLayer layerWithSession:self.session];
    preview.frame = CGRectMake(0, 0, self.view.bounds.size.width, self.view.bounds.size.height * 0.55);
    preview.videoGravity = AVLayerVideoGravityResizeAspectFill;
    [self.view.layer addSublayer:preview];
    [self.session startRunning];

    CGFloat yBase = self.view.bounds.size.height * 0.57;
    self.shutterLabel = [[UILabel alloc] initWithFrame:CGRectMake(16, yBase, self.view.bounds.size.width - 32, 60)];
    self.shutterLabel.textColor = [UIColor yellowColor];
    self.shutterLabel.font = [UIFont boldSystemFontOfSize:44];
    self.shutterLabel.textAlignment = NSTextAlignmentCenter;
    self.shutterLabel.text = @"1/125 s";
    [self.view addSubview:self.shutterLabel];

    self.evLabel = [[UILabel alloc] initWithFrame:CGRectMake(16, yBase + 58, self.view.bounds.size.width - 32, 24)];
    self.evLabel.textColor = [UIColor lightGrayColor];
    self.evLabel.font = [UIFont systemFontOfSize:15];
    self.evLabel.textAlignment = NSTextAlignmentCenter;
    self.evLabel.text = @"EV100: --";
    [self.view addSubview:self.evLabel];

    self.isoControl = [[UISegmentedControl alloc] initWithItems:@[@"50", @"100", @"200", @"400", @"800", @"1600", @"3200"]];
    self.isoControl.frame = CGRectMake(12, yBase + 95, self.view.bounds.size.width - 24, 34);
    self.isoControl.selectedSegmentIndex = 2;
    self.isoControl.tintColor = [UIColor whiteColor];
    [self.view addSubview:self.isoControl];

    self.apertureControl = [[UISegmentedControl alloc] initWithItems:@[@"1.4", @"2.0", @"2.8", @"4", @"5.6", @"8", @"11", @"16"]];
    self.apertureControl.frame = CGRectMake(12, yBase + 142, self.view.bounds.size.width - 24, 34);
    self.apertureControl.selectedSegmentIndex = 2;
    self.apertureControl.tintColor = [UIColor whiteColor];
    [self.view addSubview:self.apertureControl];

    self.timer = [NSTimer scheduledTimerWithTimeInterval:0.25 target:self selector:@selector(updateMeter) userInfo:nil repeats:YES];
}

- (void)updateMeter {
    if (!self.device) return;
    double camISO = self.device.ISO;
    double camShutter = CMTimeGetSeconds(self.device.exposureDuration);
    double camAperture = 2.2;
    if (camISO <= 0 || camShutter <= 0) return;

    double ev100 = log2((camAperture * camAperture) / camShutter * (100.0 / camISO));
    self.evLabel.text = [NSString stringWithFormat:@"EV100: %.1f (Сенсор: 1/%.0f ISO %.0f)", ev100, 1.0/camShutter, camISO];

    double targetISO = [self.isos[self.isoControl.selectedSegmentIndex] doubleValue];
    double targetN = [self.apertures[self.apertureControl.selectedSegmentIndex] doubleValue];
    double targetShutter = (targetN * targetN) / (pow(2.0, ev100) * (targetISO / 100.0));

    if (targetShutter >= 1.0) {
        self.shutterLabel.text = [NSString stringWithFormat:@"%.1f s", targetShutter];
    } else {
        self.shutterLabel.text = [NSString stringWithFormat:@"1/%.0f s", round(1.0 / targetShutter)];
    }
}
@end

@interface AppDelegate : UIResponder <UIApplicationDelegate>
@property (strong, nonatomic) UIWindow *window;
@end

@implementation AppDelegate
- (BOOL)application:(UIApplication *)application didFinishLaunchingWithOptions:(NSDictionary *)launchOptions {
    self.window = [[UIWindow alloc] initWithFrame:[[UIScreen mainScreen] bounds]];
    self.window.rootViewController = [[ViewController alloc] init];
    [self.window makeKeyAndVisible];
    return YES;
}
@end

int main(int argc, char * argv[]) {
    @autoreleasepool {
        return UIApplicationMain(argc, argv, nil, NSStringFromClass([AppDelegate class]));
    }
}
