codeunit 50202 "DIMA API Close Opp Binder"
{
    EventSubscriberInstance = Manual;

    var
        CloseCodeValue: Code[10];
        CloseDateValue: Date;
        SalesAmountValue: Decimal;
        CancelTasksValue: Boolean;

    procedure SetValues(CloseCode: Code[10]; CloseDate: Date; SalesAmount: Decimal; CancelTasks: Boolean)
    begin
        CloseCodeValue := CloseCode;
        CloseDateValue := CloseDate;
        SalesAmountValue := SalesAmount;
        CancelTasksValue := CancelTasks;
    end;

    [EventSubscriber(ObjectType::Table, Database::"Opportunity Entry", 'OnCloseOppFromOppOnBeforeStartWizard', '', false, false)]
    local procedure FillWizardValues(Opportunity: Record Opportunity; var OpportunityEntry: Record "Opportunity Entry"; var IsHandled: Boolean)
    var
        CloseOppCode: Record "Close Opportunity Code";
        ActiveEntry: Record "Opportunity Entry";
        CurrencyExchangeRate: Record "Currency Exchange Rate";
        AmountACY: Decimal;
    begin
        // Sin código de cierre: se usa el primero de tipo Ganada.
        if CloseCodeValue = '' then begin
            CloseOppCode.SetRange(Type, CloseOppCode.Type::Won);
            if not CloseOppCode.FindFirst() then
                Error('No existe un código de cierre de tipo Ganada.');
            CloseCodeValue := CloseOppCode.Code;
        end;

        if CloseDateValue = 0D then
            CloseDateValue := WorkDate();

        // Sin monto: se usa el valor de la etapa activa.
        if SalesAmountValue <> 0 then
            AmountACY := SalesAmountValue
        else begin
            ActiveEntry.SetRange("Opportunity No.", Opportunity."No.");
            ActiveEntry.SetRange(Active, true);
            if ActiveEntry.FindLast() then
                AmountACY := ActiveEntry."Estimated Value (ACY)";
        end;

        OpportunityEntry."Action Taken" := OpportunityEntry."Action Taken"::Won;
        OpportunityEntry."Close Opportunity Code" := CloseCodeValue;
        OpportunityEntry."Date of Change" := CloseDateValue;
        OpportunityEntry."Cancel Old To Do" := CancelTasksValue;
        OpportunityEntry."Currency Code" := Opportunity."Currency Code";
        OpportunityEntry."Estimated Value (ACY)" := AmountACY;
        OpportunityEntry."Calcd. Current Value (ACY)" := AmountACY;
        OpportunityEntry."Calcd. Current Value (LCY)" :=
            CurrencyExchangeRate.ExchangeAmtFCYToLCY(
                WorkDate(),
                Opportunity."Currency Code",
                AmountACY,
                CurrencyExchangeRate.ExchangeRate(WorkDate(), Opportunity."Currency Code"));

        // Guarda la hoja temporal que la pantalla normal crearia.
        if not OpportunityEntry.Insert() then
            OpportunityEntry.Modify();

        // Evita abrir la ventana Cerrar oportunidad.
        IsHandled := true;
    end;
}
