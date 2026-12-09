#include "BIS_AddonInfo.hpp"


class CfgPatches
{
    class PROTOCOL_AI_TACTICAL_ANIMATIONS
    {
        name = "PROTOCOL_AI_TACTICAL_ANIMATIONS";
        author = "Baiden";
        units[] = {};
        weapons[] = {};
        requiredVersion = 1.00;
        requiredAddons[] = {"A3_Data_F", "cba_xeh"};
    };
};
class Extended_PreInit_EventHandlers
{
    class PROTOCOL_AI_TACTICAL_ANIMATIONS
    {
        init = "call compile preprocessFileLineNumbers '\protocol_ai_tactical_animations\XEH_preInit.sqf'";
    };
};

class Extended_PostInit_EventHandlers
{
    class PROTOCOL_AI_TACTICAL_ANIMATIONS
    {
       init ="[] execVM 'protocol_ai_tactical_animations\functions\protocol_anims.sqf'";
    };
};

