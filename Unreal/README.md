# NO MERCY VEGAS • Unreal 5.5 source prototype

This is a separate port experiment. There is no packaged app here. The gameplay module has not been compiled with Unreal or checked visually. No retail art or motion capture is bundled.

## Run in an Unreal development environment

Generate project files for Vegas.uproject with Unreal 5.5 installed. Build VegasEditor in Development Editor configuration and launch the project. Press Play in the empty Entry map. The game constructs the street at runtime. The editor viewport before Play is empty by design.

On a Windows machine with Unreal 5.5 set UE_ROOT to its installation directory and run BuildEditor.bat from this folder. This builds and starts the game in a desktop window. Android and iOS still need their respective native packaging, signing and device testing.

## First route

Walk forward and slightly right toward the rival. Within 3.65 meters press Fight, then close to punching distance. Use J, K and L for jab, kick and guard. E activates the displayed prompt. Leave ends a bout. Use WASD and left or right arrow keys to move and turn. On touch use the left stick, turn pads and marked actions.

The car starts on your left. Choose Drive near it and slow to a stop to exit. The car has arcade movement with road bounds and no simulated suspension. The radar tracks the rival.

## Verification

Run the standalone test from this directory with a C++17 compiler.

    g++ -std=c++17 -Wall -Wextra -Werror -pedantic Tests/duel.cpp -o dueltest
    ./dueltest

This covers the duel rules only. Verify spawn, camera obstruction, touch input, hit contact, vehicle switching and thermal performance separately before distribution.

## Scope

The original 400-meter fictional boulevard has 18 procedural resort exteriors. The initial presentation uses engine shapes and a custom coupe. See Content/VegasArt for asset requirements. The earlier Godot venue interiors, walking crowds, race and audio are outside this port. No police, theft, licensed cars or exact Las Vegas map are included.
