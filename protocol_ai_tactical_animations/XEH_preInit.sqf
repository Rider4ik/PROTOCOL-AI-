[
    "PROTOCOL_AI_ANIMATIONS_ENABLED",
    "CHECKBOX",
    ["Enable Tactical Animations", "Enable or disable tactical animations"],
    ["PROTOCOL AI TACTICAL ANIMATIONS", "ANIMATIONS"],
    true,
    1,
    {},
    false
] call CBA_fnc_addSetting;

[
    "PROTOCOL_AI_ANIMATION_CHANCE",
    "SLIDER",
    ["Animation Chance", "Probability of AI using tactical animations"],
    ["PROTOCOL AI TACTICAL ANIMATIONS", "ANIMATIONS"],
    [0, 1, 0.6, 1],
    1,
    {},
    false
] call CBA_fnc_addSetting;

