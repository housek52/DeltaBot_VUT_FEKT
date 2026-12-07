
PROGRAM _INIT	
	// prirazeni vychoziho pohyboveho programu
	DP1.ProgramName := 'Home.st';
	
	// Provedeni funkcniho bloku robota
	DA1();
END_PROGRAM

PROGRAM _CYCLIC
	(* Insert code here *)
		
	IF home THEN
		DP1.ProgramName := 'Home.st';
		DA1.Update := TRUE;
	ELSIF select = '0' THEN // Test
		DP1.ProgramName := 'Robotic.st';
		DA1.Update := TRUE;
	ELSIF select = '1' THEN // Pick&Place
		DP1.ProgramName := 'Robotic2.st';
		DA1.Update := TRUE;
	ELSIF select = '2' THEN // Fast movement
		DP1.ProgramName := 'MoveDemo.st';
		DA1.Update := TRUE;
	ELSIF select = '3' THEN // Circle
		DP1.ProgramName := 'Circ.st';
		DA1.Update := TRUE;
	END_IF;	
	
	U := DA1.Info.JointAxisPosition[0];
	V := DA1.Info.JointAxisPosition[1];
	W := DA1.Info.JointAxisPosition[2];
END_PROGRAM

PROGRAM _EXIT
	(* Insert code here *)
END_PROGRAM

