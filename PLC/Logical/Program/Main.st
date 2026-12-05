
PROGRAM _INIT
	// reference na roboticky system
	DAxis.MpLink := ADR(g3AxDeltaB);
	DAxis1.MpLink := ADR(g3AxDeltaB1);
	// prirazeni parametru
	DAxis.Parameters := ADR(DPara);
	DAxis1.Parameters := ADR(DPara);
	// povoleni plne rychlosti
	DAxis.Override := 100;
	DAxis1.Override := 100;
	// povoleni funkcniho bloku
	DAxis.Enable := TRUE ;
	DAxis1.Enable := TRUE ;
	// prirazeni vychoziho pohyboveho programu
	//DPara.ProgramName := ’Home .st ’;
	// Provedeni funkcniho bloku robota
	DAxis();
	DAxis1();
END_PROGRAM

PROGRAM _CYCLIC
	(* Insert code here *)
	DAxis.Update := FALSE;
	DAxis.ErrorReset := FALSE;
	DAxis1.Update := FALSE;
	DAxis1.ErrorReset := FALSE;
		
	IF home THEN
		DPara.ProgramName := 'Home.st';
		DAxis.Update := TRUE;
	ELSIF select = '0' THEN // Test
		DPara.ProgramName := 'Robotic.st';
		DAxis.Update := TRUE;
	ELSIF select = '1' THEN // Pick&Place
		DPara.ProgramName := 'Robotic2.st';
		DAxis.Update := TRUE;
	ELSIF select = '2' THEN // Fast movement
		DPara.ProgramName := 'MoveDemo.st';
		DAxis.Update := TRUE;
	ELSIF select = '3' THEN // Circle
		DPara.ProgramName := 'Circ.st';
		DAxis.Update := TRUE;
	END_IF;
	
	CASE state OF
		0: // zapnuti napajeni motoru
			IF DAxis.Active AND DAxis.Info.ReadyToPowerOn
				AND DAxis.Info.CommunicationReady THEN
				DAxis.Power := TRUE ;
				state := 1;
			END_IF ;
			
		1: // nalezeni vychozich bodu
			IF DAxis.PowerOn AND NOT DAxis.IsHomed THEN
				DAxis.Home := TRUE ;
			END_IF ;
			IF DAxis.IsHomed THEN
				DAxis.Home := FALSE ;
				state := 2;
			END_IF ;
			
		2: // cekani na povel k pohybu
			IF run THEN
				DAxis.MoveProgram := TRUE;
				state := 3;
			END_IF;
			
		3: // aktivni pohyb
			IF NOT run THEN
				DAxis.MoveProgram := FALSE;
				state := 2;
			ELSIF DAxis.MoveDone THEN
				DAxis.MoveProgram := FALSE;
				run := FALSE;
				state := 2;
			END_IF;
			
		40: // errorovy stav
			DAxis.MoveDirect := FALSE;
			DAxis.MoveLinear := FALSE;
			DAxis.MoveProgram := FALSE;
			run := FALSE;
			DAxis.Power := FALSE;
			IF err THEN
				DAxis.ErrorReset := TRUE;
				DAxis.Update := TRUE;
				err := FALSE;
				state := 0;
			ELSIF NOT DAxis.Error THEN
				state := 0;
			END_IF;
	END_CASE;
	
	CASE state1 OF
		0: // zapnuti napajeni motoru
			IF DAxis1.Active AND DAxis1.Info.ReadyToPowerOn
				AND DAxis1.Info.CommunicationReady THEN
				DAxis1.Power := TRUE ;
				state1 := 1;
			END_IF ;
			
		1: // nalezeni vychozich bodu
			IF DAxis1.PowerOn AND NOT DAxis1.IsHomed THEN
				DAxis1.Home := TRUE ;
			END_IF ;
			IF DAxis1.IsHomed THEN
				DAxis1.Home := FALSE ;
				state1 := 2;
			END_IF ;
			
		2: // cekani na povel k pohybu
			IF run THEN
				DAxis1.MoveProgram := TRUE;
				state1 := 3;
			END_IF;
			
		3: // aktivni pohyb
			IF NOT run THEN
				DAxis1.MoveProgram := FALSE;
				state1 := 2;
			ELSIF DAxis1.MoveDone THEN
				DAxis1.MoveProgram := FALSE;
				run := FALSE;
				state1 := 2;
			END_IF;
			
		40: // errorovy stav
			DAxis1.MoveDirect := FALSE;
			DAxis1.MoveLinear := FALSE;
			DAxis1.MoveProgram := FALSE;
			run := FALSE;
			DAxis1.Power := FALSE;
			IF err THEN
				DAxis1.ErrorReset := TRUE;
				DAxis1.Update := TRUE;
				err := FALSE;
				state1 := 0;
			ELSIF NOT DAxis1.Error THEN
				state1 := 0;
			END_IF;
	END_CASE;
	
	U := DAxis.Info.JointAxisPosition[0];
	V := DAxis.Info.JointAxisPosition[1];
	W := DAxis.Info.JointAxisPosition[2];
	
	IF DAxis.Error THEN
		state := 40;
	ELSE
		err := FALSE;
	END_IF;
	
	DAxis();
	DAxis1();
END_PROGRAM

PROGRAM _EXIT
	(* Insert code here *)
	DAxis.Power := FALSE ;
	DAxis.Home := FALSE ;
	DAxis.MoveDirect := FALSE ;
	DAxis.MoveLinear := FALSE ;
	DAxis.MoveProgram := FALSE ;
	DAxis.Enable := FALSE ;
	
	DAxis1.Power := FALSE ;
	DAxis1.Home := FALSE ;
	DAxis1.MoveDirect := FALSE ;
	DAxis1.MoveLinear := FALSE ;
	DAxis1.MoveProgram := FALSE ;
	DAxis1.Enable := FALSE ;
	// provedeni funkcniho bloku robota
	DAxis();
	DAxis1();
END_PROGRAM

