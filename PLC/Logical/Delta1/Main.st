PROGRAM _INIT
	DA1.MpLink := ADR(g3AxDeltaB);
	DA1.Parameters := ADR(DP1);
	DA1.Override := 100;
	DA1.Enable := TRUE ;
	DA1();
END_PROGRAM

PROGRAM _CYCLIC
	DA1.Update := FALSE;
	DA1.ErrorReset := FALSE;
	
	CASE state OF
		0: // zapnuti napajeni motoru
			IF DA1.Active AND DA1.Info.ReadyToPowerOn
				AND DA1.Info.CommunicationReady THEN
				DA1.Power := TRUE ;
				state := 1;
			END_IF ;
			
		1: // nalezeni vychozich bodu
			IF DA1.PowerOn AND NOT DA1.IsHomed THEN
				DA1.Home := TRUE ;
			END_IF ;
			IF DA1.IsHomed THEN
				DA1.Home := FALSE ;
				state := 2;
			END_IF ;
			
		2: // cekani na povel k pohybu
			IF run THEN
				DA1.MoveProgram := TRUE;
				state := 3;
			END_IF;
			
		3: // aktivni pohyb
			IF NOT run THEN
				DA1.MoveProgram := FALSE;
				state := 2;
			ELSIF DA1.MoveDone THEN
				DA1.MoveProgram := FALSE;
				run := FALSE;
				state := 2;
			END_IF;
			
		40: // errorovy stav
			DA1.MoveDirect := FALSE;
			DA1.MoveLinear := FALSE;
			DA1.MoveProgram := FALSE;
			run := FALSE;
			DA1.Power := FALSE;
			IF err THEN
				DA1.ErrorReset := TRUE;
				DA1.Update := TRUE;
				err := FALSE;
				state := 0;
			ELSIF NOT DA1.Error THEN
				state := 0;
			END_IF;
	END_CASE;
	
	IF DA1.Error THEN
		state := 40;
	ELSE
		err := FALSE;
	END_IF;
	
	DA1();
END_PROGRAM

PROGRAM _EXIT
	DA1.Power := FALSE ;
	DA1.Home := FALSE ;
	DA1.MoveDirect := FALSE ;
	DA1.MoveLinear := FALSE ;
	DA1.MoveProgram := FALSE ;
	DA1.Enable := FALSE ;
	 
	DA1();
END_PROGRAM
