if (
	isNil "tsp_fnc_animate_tactical" ||
	{isNil "tsp_fnc_animate_stop"} ||
	{isNil "tsp_fnc_animate_gate"}
) exitWith {};

[] spawn {
	if (isNil "PROTOCOL_AI_ANIMATIONS_ENABLED") then {PROTOCOL_AI_ANIMATIONS_ENABLED = true};
	if (isNil "PROTOCOL_AI_COMBAT_ANIMATION_CHANCE") then {PROTOCOL_AI_COMBAT_ANIMATION_CHANCE = 0.6};
	while {true} do {
		if (PROTOCOL_AI_ANIMATIONS_ENABLED) then {
		{
			private _group = _x;

			{
				private _unit = _x;

				if (local _unit && {alive _unit} && {!isPlayer _unit} &&  {!isRemoteControlling _unit} ) then {

					if (isNil {_unit getVariable "PROTOCOL_AI_ANIM_FIRED_EH"}) then {

						private _eh = _unit addEventHandler ["Fired", {
							params ["_unit"];

							_unit setVariable [
								"PROTOCOL_AI_ANIM_LAST_SHOT",
								time
							];
						}];

						_unit setVariable [
							"PROTOCOL_AI_ANIM_FIRED_EH",
							_eh
						];
					};

					private _assignedTarget = assignedTarget _unit;

					private _hasEnemyTarget =
						!isNull _assignedTarget &&
						{alive _assignedTarget} &&
						{((side _unit) getFriend (side _assignedTarget)) < 0.6};

					private _lastShot = _unit getVariable [
						"PROTOCOL_AI_ANIM_LAST_SHOT",
						-100
					];

					private _recentFire = time - _lastShot < 12;

					private _inCombat =
						behaviour _unit == "COMBAT" ||
						_hasEnemyTarget ||
						_recentFire;

					private _category = if (_inCombat) then {
						"COMBAT"
					} else {
						"NONE"
					};

					private _previousCategory = _unit getVariable [
						"PROTOCOL_AI_ANIM_CATEGORY",
						"NONE"
					];

					private _currentAnimation = _unit getVariable [
						"PROTOCOL_AI_ANIM_STATE",
						""
					];

					if (_category != _previousCategory) then {

						if (
							_currentAnimation in ["OVER", "CANT"] ||
							{"tactical" in toLower (gestureState _unit)}
						) then {
							[_unit, false, true, true, true] call tsp_fnc_animate_stop;
						};

						_unit setVariable [
							"PROTOCOL_AI_ANIM_OVER_TOKEN",
							(_unit getVariable ["PROTOCOL_AI_ANIM_OVER_TOKEN", 0]) + 1
						];

						_unit setVariable [
							"PROTOCOL_AI_ANIM_STATE",
							""
						];

						_unit setVariable [
							"PROTOCOL_AI_ANIM_NEXT_CHANGE",
							0
						];

						_unit setVariable [
							"PROTOCOL_AI_ANIM_CATEGORY",
							_category
						];
					};

					private _nextChange = _unit getVariable [
						"PROTOCOL_AI_ANIM_NEXT_CHANGE",
						0
					];

					private _validUnit =
						vehicle _unit == _unit &&
						currentWeapon _unit != "" &&
						stance _unit in ["STAND", "CROUCH"] &&
						{!(_unit getVariable ["ACE_isUnconscious", false])};

					private _isReloading =
						"reload" in toLower (animationState _unit);

					private _canChange =
						_validUnit &&
						{!_isReloading} &&
						{time - _lastShot >= 3} &&
						{[_unit] call tsp_fnc_animate_gate};

					if (!_validUnit) then {

						if (
							_currentAnimation in ["OVER", "CANT"] ||
							{"tactical" in toLower (gestureState _unit)}
						) then {
							[_unit, false, true, true, true] call tsp_fnc_animate_stop;
						};

						_unit setVariable [
							"PROTOCOL_AI_ANIM_OVER_TOKEN",
							(_unit getVariable ["PROTOCOL_AI_ANIM_OVER_TOKEN", 0]) + 1
						];

						_unit setVariable [
							"PROTOCOL_AI_ANIM_STATE",
							""
						];

						_unit setVariable [
							"PROTOCOL_AI_ANIM_NEXT_CHANGE",
							time + 3
						];
					};

					if (
						_category == "COMBAT" &&
						{_canChange} &&
						{time >= _nextChange}
					) then {

						private _combatChance = missionNamespace getVariable [
							"PROTOCOL_AI_COMBAT_ANIMATION_CHANCE",
							0.6
						];

						if (random 1 < _combatChance) then {

							private _choices = ["OVER"];

							if (
								!isNil "tsp_cba_animate_cant" &&
								{tsp_cba_animate_cant}
							) then {
								_choices pushBack "CANT";
							};

							private _available = _choices select {
								_x != _currentAnimation
							};

							if (_available isEqualTo []) then {
								_available = _choices;
							};

							private _animation = selectRandom _available;

							private _mode = switch (_animation) do {
								case "OVER": {"over"};
								case "CANT": {"cant"};
								default {""};
							};

							if (_mode != "") then {

								[_unit, _mode, "lnon"] call tsp_fnc_animate_tactical;

								_unit setVariable [
									"PROTOCOL_AI_ANIM_STATE",
									_animation
								];

								_unit setVariable [
									"PROTOCOL_AI_ANIM_NEXT_CHANGE",
									time + 20 + random 20
								];

								if (_animation in ["OVER", "CANT"]) then {

									private _animationToken =
										(_unit getVariable [
											"PROTOCOL_AI_ANIM_OVER_TOKEN",
											0
										]) + 1;

									_unit setVariable [
										"PROTOCOL_AI_ANIM_OVER_TOKEN",
										_animationToken
									];

									private _animationDuration = switch (_animation) do {
										case "OVER": {4};
										case "CANT": {12};
										default {0};
									};

									[_unit, _animationToken, _animation, _animationDuration] spawn {
										params [
											"_unit",
											"_animationToken",
											"_animation",
											"_animationDuration"
										];

										sleep _animationDuration;

										if (
											alive _unit &&
											{
												(_unit getVariable [
													"PROTOCOL_AI_ANIM_OVER_TOKEN",
													-1
												]) == _animationToken
											} &&
											{
												(_unit getVariable [
													"PROTOCOL_AI_ANIM_STATE",
													""
												]) == _animation
											}
										) then {

											[_unit, false, true, true, true] call tsp_fnc_animate_stop;

											_unit setVariable [
												"PROTOCOL_AI_ANIM_STATE",
												""
											];
										};
									};
								};
							};

						} else {

							_unit setVariable [
								"PROTOCOL_AI_ANIM_NEXT_CHANGE",
								time + 20 + random 20
							];
						};
					};
				};

			} forEach units _group;

		} forEach allGroups;

		sleep 1;
	};

	};
};


