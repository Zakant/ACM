#define COMPONENT phoenix
#define COMPONENT_BEAUTIFIED Phoenix
#include "\x\ACM\addons\main\script_mod.hpp"

// #define DEBUG_ENABLED_CBRN
// #define DISABLE_COMPILE_CACHE

#ifdef DEBUG_ENABLED_PHOENIX
    #define DEBUG_MODE_FULL
#endif

#ifdef DEBUG_SETTINGS_PHOENIX
    #define DEBUG_SETTINGS DEBUG_SETTINGS_PHOENIX
#endif

#include "\x\ACM\addons\main\script_macros.hpp"

#define PHOENIX_TICK_INTERVAL 1.0 // [s]

#define ACM_Rhythm_Sinus 0
