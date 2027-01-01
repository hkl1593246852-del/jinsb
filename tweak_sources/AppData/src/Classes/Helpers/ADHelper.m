//
//  ADHelper.m
//  AppData
//
//  Created by Fouad Raheb on 6/29/20.
//

#import "ADHelper.h"

@implementation ADHelper

+ (instancetype)sharedInstance {
    static dispatch_once_t p = 0;
    __strong static ADHelper *_sharedInstance = nil;
    dispatch_once(&p, ^{
        _sharedInstance = [[self alloc] init];
    });
    return _sharedInstance;
}

#pragma mark - Resources

+ (UIImage *)imageNamed:(NSString *)imageName {
    static NSDictionary *symbols;
    static dispatch_once_t once;
    dispatch_once(&once, ^{
        symbols = @{
            @"AppDataIcon": @"app.badge.fill",
            @"AppDataIcon12": @"app.badge.fill",
            @"AppDataIconWhite": @"app.badge.fill",
            @"ClearBadge": @"xmark.circle",
            @"ClearCache": @"trash",
            @"ClearData": @"trash.fill",
            @"ResetPermissions": @"hand.raised",
            @"OffloadApp": @"arrow.down.circle",
            @"ChevronLeft": @"chevron.left",
            @"ChevronRight": @"chevron.right",
            @"ChevronUp": @"chevron.up",
            @"ChevronDown": @"chevron.down",
            @"ClipboardButton": @"doc.on.doc",
            @"EditIconButton": @"pencil",
            @"AppStoreButton": @"arrow.up.right.square",
        };
        if (@available(iOS 13.0, *)) { } else { }
    });
    NSString *name = symbols[imageName] ?: @"questionmark.circle";
    return [UIImage systemImageNamed:name];
}

#pragma mark - Helpers

+ (void)openDirectoryAtURL:(NSURL *)url fromController:(UIViewController *)controller {
    NSString *path = [url.path stringByAddingPercentEncodingWithAllowedCharacters:[NSCharacterSet URLQueryAllowedCharacterSet]];
    if ([[UIApplication sharedApplication] canOpenURL:[NSURL URLWithString:@"filza://"]]) {
        NSURL *filzaURL = [NSURL URLWithString:[@"filza://view" stringByAppendingString:path]];
        [[UIApplication sharedApplication] openURL:filzaURL options:@{} completionHandler:nil];
    } else if ([[UIApplication sharedApplication] canOpenURL:[NSURL URLWithString:@"ifile://"]]) {
        NSURL *ifileURL = [NSURL URLWithString:[@"ifile://file://" stringByAppendingString:path]];
        [[UIApplication sharedApplication] openURL:ifileURL options:@{} completionHandler:nil];
    } else {
        UIAlertController *alertController = [UIAlertController alertControllerWithTitle:@"AppData" message:@"Install Filza app to open the selected directory" preferredStyle:UIAlertControllerStyleAlert];
        [alertController addAction:[UIAlertAction actionWithTitle:@"Okay" style:UIAlertActionStyleDefault handler:nil]];
        [controller presentViewController:alertController animated:YES completion:nil];
    }
}

+ (SBSApplicationShortcutItem *)applicationShortcutItem {
    SBSApplicationShortcutItem *shortcutItem = [[NSClassFromString(@"SBSApplicationShortcutItem") alloc] init];
    shortcutItem.localizedTitle = @"AppData";
    shortcutItem.type = kSBApplicationShortcutItemType;
    
    NSData *imageData = nil;
    UIImage *icon = [self imageNamed:([UITraitCollection currentTraitCollection].userInterfaceStyle == UIUserInterfaceStyleDark) ? @"AppDataIconWhite" : @"AppDataIcon"];
    if (icon) {
        if (@available(iOS 13, *)) icon = [icon imageWithRenderingMode:UIImageRenderingModeAlwaysTemplate];
        imageData = UIImagePNGRepresentation(icon);
    }
    Class customIconClass = NSClassFromString(@"SBSApplicationShortcutCustomImageIcon");
    if (imageData && customIconClass) {
        SBSApplicationShortcutCustomImageIcon *iconImage = [[customIconClass alloc] initWithImagePNGData:imageData];
        if (iconImage) [shortcutItem setIcon:iconImage];
    }
    return shortcutItem;
}

@end
