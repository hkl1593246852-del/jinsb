//
//  ADAppTerminator.m
//  AppData
//
//  Created by udevs on 21/11/2020.
//

#import <Foundation/Foundation.h>
#import <dlfcn.h>
#import "ADTerminator.h"

static SBSApplicationTerminationAssertionRef (*SBSApplicationTerminationAssertionCreateWithError_Ptr)(void *unknown, NSString *bundleIdentifier, int reason, int *outError);

static void (*SBSApplicationTerminationAssertionInvalidate_Ptr)(SBSApplicationTerminationAssertionRef assertion);

static void initializeFunctions(void);
static void initializeFunctions(void) {
    static dispatch_once_t once;
    dispatch_once(&once, ^{
        void *handle = NULL;
        if (@available(iOS 13, *)) {
            handle = dlopen("/System/Library/PrivateFrameworks/SpringBoard.framework/SpringBoard", RTLD_LAZY);
        } else {
            handle = dlopen("/System/Library/PrivateFrameworks/SpringBoardServices.framework/SpringBoardServices", RTLD_LAZY);
        }
        if (handle) {
            SBSApplicationTerminationAssertionCreateWithError_Ptr = dlsym(handle, "SBSApplicationTerminationAssertionCreateWithError");
            SBSApplicationTerminationAssertionInvalidate_Ptr = dlsym(handle, "SBSApplicationTerminationAssertionInvalidate");
        }
    });
}

SBSApplicationTerminationAssertionRef SBSApplicationTerminationAssertionCreateWithError(void *unknown, NSString *bundleIdentifier, int reason, int *outError) {
    initializeFunctions();
    if (SBSApplicationTerminationAssertionCreateWithError_Ptr) {
        return SBSApplicationTerminationAssertionCreateWithError_Ptr(unknown, bundleIdentifier, reason, outError);
    }
    return NULL;
}

void SBSApplicationTerminationAssertionInvalidate(SBSApplicationTerminationAssertionRef assertion) {
    initializeFunctions();
    if (SBSApplicationTerminationAssertionInvalidate_Ptr) {
        return SBSApplicationTerminationAssertionInvalidate_Ptr(assertion);
    }
}


