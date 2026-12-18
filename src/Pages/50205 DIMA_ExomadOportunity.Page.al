page 50205 "DIMA Exomad Oportunities API"
{
    PageType = API;

    APIPublisher = 'dima';
    APIGroup = 'crm';
    APIVersion = 'v1.0';

    EntityName = 'exomadOportunity';
    EntitySetName = 'exomadOportunities';

    DelayedInsert = true;

    SourceTable = Opportunity;
    ODataKeyFields = SystemId;

    InsertAllowed = true;
    ModifyAllowed = false;
    DeleteAllowed = false;

    layout
    {
        area(Content)
        {
            repeater(General)
            {
                field(id; Rec.SystemId) { Editable = false; }
                field(OpportunityID; Rec."No.") { Editable = false; }
                field(Description; Rec."Description")
                {
                    trigger OnValidate()
                    begin
                        RegisterFieldSet(Rec.FieldNo("Description"));
                    end;
                }
                field(Contact; Rec."Contact No.")
                {
                    trigger OnValidate()
                    begin
                        RegisterFieldSet(Rec.FieldNo("Contact No."));
                    end;
                }
                field(Probability; Probability) { }
                field(Amount; Amount) { }
                field(DecisionDate; DecisionDate) { }
                field(NegotiationStage; NegotiationStage) { }
            }
        }
    }

    var
        TempFieldSet: Record Field temporary;
        Probability: Decimal;
        Amount: Decimal;
        DecisionDate: Date;
        NegotiationStage: Integer;

    local procedure RegisterFieldSet(FieldNumber: Integer)
    begin
        if not TempFieldSet.Get(Database::Customer, FieldNumber) then begin
            TempFieldSet.Init();
            TempFieldSet.TableNo := Database::Customer;
            TempFieldSet."No." := FieldNumber;
            TempFieldSet.Insert();
        end;
    end;

    trigger OnNewRecord(BelowxRec: Boolean)
    begin
        Rec.SetDefaultSalesCycle();
    end;

    trigger OnInsertRecord(BelowxRec: Boolean): Boolean
    var
        Opportunity: Record Opportunity;
        SalesCycleStage: Record "Sales Cycle Stage";
        OpportunityEntry: Record "Opportunity Entry";
        CurrencyExchangeRate: Record "Currency Exchange Rate";
    begin
        // Validaciones
        if not TempFieldSet.Get(Database::Customer, Rec.FieldNo(Description)) then
            Error('Description is required.');
        if not TempFieldSet.Get(Database::Customer, Rec.FieldNo("Contact No.")) then
            Error('Contact is required.');
        if Probability = 0 then
            Error('Probability is required.');
        if (Probability < 0) or (Probability > 100) then
            Error('Probability is invalid, It must be between 1 and 100.');
        if Amount = 0 then
            Error('Amount is required.');
        if Amount < 0 then
            Error('Amount is invalid, It must be a positive value.');
        if NegotiationStage = 0 then
            Error('Negotiation Stage is required.');

        SalesCycleStage.SetRange("Sales Cycle Code", Rec."Sales Cycle Code");
        if not SalesCycleStage.FindFirst() then
            Error('Sales Cycle Not Found');

        SalesCycleStage.Reset();
        SalesCycleStage.SetRange("Sales Cycle Code", Rec."Sales Cycle Code");
        SalesCycleStage.SetRange(Stage, NegotiationStage);
        if not SalesCycleStage.FindFirst() then
            Error('Negotiation Stage not found in Sales Cycle.');


        Opportunity.Init();
        Opportunity.Validate("Description", Rec.Description);
        Opportunity.Validate("Contact No.", Rec."Contact No.");
        Opportunity.Validate("Sales Cycle Code", Rec."Sales Cycle Code");
        Opportunity.Insert(true);

        SalesCycleStage.Reset();
        SalesCycleStage.SetRange("Sales Cycle Code", Opportunity."Sales Cycle Code");
        SalesCycleStage.SetRange(Stage, NegotiationStage);
        if SalesCycleStage.FindFirst() then begin
            OpportunityEntry.Init();
            OpportunityEntry."Sales Cycle Stage" := SalesCycleStage.Stage;
            OpportunityEntry."Sales Cycle Stage Description" := SalesCycleStage.Description;
            OpportunityEntry.Validate("Currency Code", Opportunity."Currency Code");
            OpportunityEntry.Validate("Date of Change", WorkDate());
            if DecisionDate > 0D then
                OpportunityEntry.Validate("Estimated Close Date", DecisionDate);
            OpportunityEntry.Validate("Completed %", SalesCycleStage."Completed %");
            OpportunityEntry.Validate("Chances of Success %", Probability);
            OpportunityEntry.InitOpportunityEntry(Opportunity);
            OpportunityEntry.InsertEntry(OpportunityEntry, false, false);
            OpportunityEntry.UpdateEstimates();
            if DecisionDate = 0D then
                OpportunityEntry."Estimated Close Date" := DecisionDate;
            OpportunityEntry."Estimated Value (ACY)" := Amount;
            OpportunityEntry."Estimated Value (LCY)" := CurrencyExchangeRate.ExchangeAmtFCYToLCY(
                        WorkDate(),
                        Opportunity."Currency Code",
                        OpportunityEntry."Estimated Value (ACY)",
                        CurrencyExchangeRate.ExchangeRate(
                            WorkDate(),
                            Opportunity."Currency Code")
                    );

            OpportunityEntry."Calcd. Current Value (LCY)" := OpportunityEntry."Probability %" * OpportunityEntry."Estimated Value (LCY)" / 100;
            OpportunityEntry."Calcd. Current Value (ACY)" := OpportunityEntry."Probability %" * OpportunityEntry."Estimated Value (ACY)" / 100;
            OpportunityEntry.Modify();
        end else
            Error('Sales Cycle Not Found');

        exit(false);
    end;
}