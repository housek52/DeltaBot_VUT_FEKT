PROGRAM _INIT
	DA2.MpLink := ADR(g3AxDeltaB1);
	DA2.Parameters := ADR(DP2);
	DA2.Override := 100;
	DA2.Enable := TRUE ;
	DA2();
END_PROGRAM

PROGRAM _CYCLIC
	DA2.Update := FALSE;
	DA2.ErrorReset := FALSE;
	
	CASE state OF
		0: // zapnuti napajeni motoru
			IF DA2.Active AND DA2.Info.ReadyToPowerOn
				AND DA2.Info.CommunicationReady THEN
				DA2.Power := TRUE ;
				state := 1;
			END_IF ;
			
		1: // nalezeni vychozich bodu
			IF DA2.PowerOn AND NOT DA2.IsHomed THEN
				DA2.Home := TRUE ;
			END_IF ;
			IF DA2.IsHomed THEN
				DA2.Home := FALSE ;
				state := 2;
			END_IF ;
		(*	
		2: // cekani na povel k pohybu
			IF run THEN
				DA2.MoveProgram := TRUE;
				state := 3;
			END_IF;
			
		3: // aktivni pohyb
			IF NOT run THEN
				DA2.MoveProgram := FALSE;
				state := 2;
			ELSIF DA2.MoveDone THEN
				DA2.MoveProgram := FALSE;
				run := FALSE;
				state := 2;
			END_IF;
		*)	
		40: // errorovy stav
			DA2.MoveDirect := FALSE;
			DA2.MoveLinear := FALSE;
			DA2.MoveProgram := FALSE;
			run := FALSE;
			DA2.Power := FALSE;
			IF err THEN
				DA2.ErrorReset := TRUE;
				DA2.Update := TRUE;
				err := FALSE;
				state := 0;
			ELSIF NOT DA2.Error THEN
				state := 0;
			END_IF;
	END_CASE;
	
	IF DA2.Error THEN
		state := 40;
	ELSE
		err := FALSE;
	END_IF;
	
	DA2();
END_PROGRAM

PROGRAM _EXIT
	DA2.Power := FALSE ;
	DA2.Home := FALSE ;
	DA2.MoveDirect := FALSE ;
	DA2.MoveLinear := FALSE ;
	DA2.MoveProgram := FALSE ;
	DA2.Enable := FALSE ;
	 
	DA2();
END_PROGRAM
