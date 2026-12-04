#define SDL_MAIN_HANDLED
#import <UIKit/UIKit.h>
#import <SDL3/SDL_main.h>
#import "libmeui.h"

int main(int argc, char *argv[]) {
    return SDL_RunApp(argc, argv, meui_main, NULL);
}
