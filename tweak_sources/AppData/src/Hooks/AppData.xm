#import "ADDataViewController.h"
#import "ADAppData.h"
#import "ADHelper.h"
#import "ADSettings.h"

%group SHARED_HOOKS

#pragma mark - Swipe Up / Down on Icon

%hook SBIconImageView

%property (nonatomic, retain) UISwipeGestureRecognizer *adSwipeUpGestureRecognizer;
%property (nonatomic, retain) UISwipeGestureRecognizer *adSwipeDownGestureRecognizer;

- (SBIconImageView *)initWithFrame:(CGRect)arg1 {
    SBIconImageView *r = %orig;
    if (![r isKindOfClass:NSClassFromString(@"SBFolderIconImageView")]
        && [r respondsToSelector:@selector(setAdSwipeUpGestureRecognizer:)]) {
        [[NSNotificationCenter defaultCenter] addObserver:r selector:@selector(appDataPreferencesChanged) name:kAppDataSwipeUpPreferencesChangedNotification object:nil];

        self.adSwipeUpGestureRecognizer = [[UISwipeGestureRecognizer alloc] initWithTarget:r action:@selector(appDataDidSwipeUp:)];
        self.adSwipeUpGestureRecognizer.direction = UISwipeGestureRecognizerDirectionUp;
        self.adSwipeDownGestureRecognizer = [[UISwipeGestureRecognizer alloc] initWithTarget:r action:@selector(appDataDidSwipeDown:)];
        self.adSwipeDownGestureRecognizer.direction = UISwipeGestureRecognizerDirectionDown;
        r.userInteractionEnabled = YES;

        [self appDataPreferencesChanged];
    }
    return r;
}

%new
- (void)appDataPreferencesChanged {
    if ([ADSettings swipeUpEnabled]) {
        if (![self.gestureRecognizers containsObject:self.adSwipeUpGestureRecognizer]) [self addGestureRecognizer:self.adSwipeUpGestureRecognizer];
    } else if ([self.gestureRecognizers containsObject:self.adSwipeUpGestureRecognizer]) {
        [self removeGestureRecognizer:self.adSwipeUpGestureRecognizer];
    }
    if ([ADSettings swipeDownEnabled]) {
        if (![self.gestureRecognizers containsObject:self.adSwipeDownGestureRecognizer]) [self addGestureRecognizer:self.adSwipeDownGestureRecognizer];
    } else if ([self.gestureRecognizers containsObject:self.adSwipeDownGestureRecognizer]) {
        [self removeGestureRecognizer:self.adSwipeDownGestureRecognizer];
    }
}

%new
- (void)appDataDidSwipeUp:(UIGestureRecognizer *)gesture {
    if (gesture.state == UIGestureRecognizerStateEnded) {
        [ADDataViewController presentControllerFromSBIconImageView:self fromContextMenu:NO];
    }
}

%new
- (void)appDataDidSwipeDown:(UIGestureRecognizer *)gesture {
    if (gesture.state == UIGestureRecognizerStateEnded) {
        [ADDataViewController presentControllerFromSBIconImageView:self fromContextMenu:NO];
    }
}

%end

#pragma mark - Custom App Icon Name

%hook SBApplication

- (NSString *)displayName {
    if ([self respondsToSelector:@selector(bundleIdentifier)]) {
        NSString *customAppName = [ADSettings customAppNameForBundleIdentifier:self.bundleIdentifier];
        return customAppName ? : %orig;
    }
    return %orig;
}

%end

%end

#pragma mark - ForceTouch / Long Press Menu

%group IOS13_AND_NEWER_HOOKS

%hook SBIconView

- (void)setApplicationShortcutItems:(NSArray *)items {
    if ([ADSettings forceTouchMenuEnabled] && [self ad_isSupportedIcon]) {
        NSMutableArray *newItems = [NSMutableArray arrayWithArray:items ?: @[]];
        SBSApplicationShortcutItem *shortcutItem = [ADHelper applicationShortcutItem];
        if (shortcutItem) [newItems insertObject:shortcutItem atIndex:0];
        %orig(newItems);
    } else {
        %orig;
    }
}

+ (void)activateShortcut:(SBSApplicationShortcutItem *)item withBundleIdentifier:(NSString *)bundleID forIconView:(SBIconView *)iconView {
    if ([item.type isEqualToString:kSBApplicationShortcutItemType]) {
        [ADDataViewController presentControllerFromSBIconView:iconView bundleIdentifier:bundleID fromContextMenu:YES];
    } else {
        %orig;
    }
}

%new
- (BOOL)ad_isSupportedIcon {
    if ([self respondsToSelector:@selector(icon)]) {
        return ![self.icon isKindOfClass:NSClassFromString(@"SBFolderIcon")]
            && ![self.icon isKindOfClass:NSClassFromString(@"SBWidgetIcon")];
    }
    return YES;
}

%end

// iOS 17+ builds the menu from SBHIconViewApplicationShortcutsContextMenuProvider.
%hook SBHIconViewApplicationShortcutsContextMenuProvider

- (NSArray *)effectiveApplicationShortcutItemsForIconView:(SBIconView *)iconView {
    NSArray *items = %orig;
    if (![ADSettings forceTouchMenuEnabled]) return items;
    NSMutableArray *newItems = [NSMutableArray arrayWithArray:items ?: @[]];
    for (SBSApplicationShortcutItem *it in newItems) {
        if ([it.type isEqualToString:kSBApplicationShortcutItemType]) return newItems;
    }
    SBSApplicationShortcutItem *shortcutItem = [ADHelper applicationShortcutItem];
    if (shortcutItem) [newItems insertObject:shortcutItem atIndex:0];
    return newItems;
}

+ (void)activateShortcut:(SBSApplicationShortcutItem *)item withBundleIdentifier:(NSString *)bundleID forIconView:(SBIconView *)iconView {
    if ([item.type isEqualToString:kSBApplicationShortcutItemType]) {
        [ADDataViewController presentControllerFromSBIconView:iconView bundleIdentifier:bundleID fromContextMenu:YES];
    } else {
        %orig;
    }
}

%end

%hook SBSApplicationShortcutItem

- (BOOL)sbh_isSystemShortcut {
    if ([self respondsToSelector:@selector(type)] && [self.type respondsToSelector:@selector(isEqualToString:)]
        && [self.type isEqualToString:kSBApplicationShortcutItemType]) return YES;
    return %orig;
}

- (NSUInteger)sbh_shortcutSection {
    if ([self respondsToSelector:@selector(type)] && [self.type respondsToSelector:@selector(isEqualToString:)]
        && [self.type isEqualToString:kSBApplicationShortcutItemType]) return 2;
    return %orig;
}

%end

%end

%group IOS12_AND_OLDER_HOOKS

%hook SBUIAppIconForceTouchControllerDataProvider

- (id)applicationShortcutItems {
    if ([ADSettings forceTouchMenuEnabled]) {
        NSMutableArray *newItems = [NSMutableArray arrayWithArray:%orig ?: @[]];
        SBSApplicationShortcutItem *shortcutItem = [ADHelper applicationShortcutItem];
        if (shortcutItem) [newItems insertObject:shortcutItem atIndex:0];
        return newItems;
    }
    return %orig;
}

%end

%hook SBUIAppIconForceTouchController

- (void)appIconForceTouchShortcutViewController:(id)arg1 activateApplicationShortcutItem:(SBSApplicationShortcutItem *)item {
    if ([item.type isEqualToString:kSBApplicationShortcutItemType]) {
        [self dismissAnimated:YES withCompletionHandler:nil];
        SBUIAppIconForceTouchControllerDataProvider *_dataProvider = [self valueForKey:@"_dataProvider"];
        SBIconView *iconView = (SBIconView *)_dataProvider.gestureRecognizer.view;
        dispatch_after(dispatch_time(DISPATCH_TIME_NOW, 0.2 * NSEC_PER_SEC), dispatch_get_main_queue(), ^{
            [ADDataViewController presentControllerFromSBIconView:iconView fromContextMenu:YES];
        });
    } else {
        %orig;
    }
}

%end

%end

%ctor {
    NSLog(@"[AppData] native constructor");
    %init(SHARED_HOOKS);
    if (@available(iOS 13, *)) {
        %init(IOS13_AND_NEWER_HOOKS);
    } else {
        %init(IOS12_AND_OLDER_HOOKS);
    }
    NSLog(@"[AppData] native constructor done");
}
