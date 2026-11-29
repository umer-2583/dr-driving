Dr. Driving Lite

A small Dr. Driving style game in 16-bit x86 assembly (NASM), made for our COAL project at FAST-NU. It runs as a DOS .com file in DOSBox.

Build and run
nasm proj__25L-3050_24L-2583__COAL_v2.asm -o coal.com

Open DOSBox, mount the folder and run coal.com.

Menu
1 starts the Highway level
2 starts the Parking level
ESC exits
Level 1: Highway

Text-mode game. Drive 1000 m down a 3-lane road without running out of fuel or time.

Traffic cars come at you in all three lanes.
Fuel, time, distance and score are shown on the dashboard.
You lose if fuel hits zero or the time runs out. You win at 1000 m.
Each part of the game (traffic, fuel, time, distance, score, road scroll, lane change, speed) runs as its own task. A timer interrupt switches between them in round-robin order, and a custom keyboard interrupt reads the keys.

Controls

Key	Action
Up	Speed up
Space	Brake
Down	Reverse (only from a stop)
Left / Right	Change lane
ESC	Back to menu
Level 2: Parking

VGA graphics (320x200, 256 colours). Drive into the lot and stop inside the green bay before time runs out.

You win by lining up with the bay, going far enough in and stopping.
You lose if you are off-line when you reach the bay (hit a car or cone) or the time bar empties.
A parking sensor shows the distance and fills 9 dots from green to red as you get close.
The view zooms in as you drive, and the scene slides sideways when you steer.
Cockpit: bonnet, speedometer, gear box (N/D/R), fuel gauge, lit pedals, rear-view mirror and a steering wheel that moves with the keys.
Each frame is drawn off-screen and then copied to the screen, so it doesn't flicker.

Controls

Key	Action
Up	Gas
Down	Reverse (only from a stop)
Space	Brake
Left / Right	Steer
ESC	Back to menu

Let go of the gas and the car slows down by itself.

Files
proj__25L-3050_24L-2583__COAL_v2.asm: the whole game in one file
Team

25L-3050 and 24L-2583, Section BDS-3A, Fall 2026
