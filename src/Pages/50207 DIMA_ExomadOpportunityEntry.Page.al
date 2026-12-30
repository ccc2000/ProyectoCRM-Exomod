page 50207 "DIMA Oportunity Entry API"
{
    PageType = API;

    APIPublisher = 'dima';
    APIGroup = 'crm';
    APIVersion = 'v1.0';

    EntityName = 'opportunityEntry';
    EntitySetName = 'opportunitiesEntries';

    DelayedInsert = true;

    SourceTable = "Opportunity Entry";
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
                field(opportunityEntryID; Rec."Entry No.") { Editable = false; }
                field(opportunityID; Rec."Opportunity No.") { Editable = false; }
                field(actionTaken; Rec."Action Taken") { }
                field(active; Rec.Active) { Editable = false; }
                field(dateOfChange; Rec."Date of Change") { }
                field(estimatedCloseDate; Rec."Estimated Close Date") { }
                field(dateClosed; Rec."Date Closed") { }
                field(daysOpen; Rec."Days Open") { }
                field(salesCycleStageDescription; Rec."Sales Cycle Stage Description") { }
                field(currencyCode; Rec."Currency Code") { Editable = false; }
                field(estimatedValueACY; Rec."Estimated Value (ACY)")
                {
                    trigger OnValidate()
                    begin
                        RegisterFieldSet(Rec.FieldNo("Estimated Value (ACY)"));
                    end;
                }
                field(calcdCurrentValueACY; Rec."Calcd. Current Value (ACY)") { editable = false; }
                field(completed; Rec."Completed %") { Editable = false; }
                field(chancesofSuccess; Rec."Chances of Success %") { }
                field(salesCycle; Rec."Sales Cycle Code") { }
                field(negotiationStage; Rec."Sales Cycle Stage") { }
                field(probability; Rec."Probability %")
                {
                    trigger OnValidate()
                    begin
                        RegisterFieldSet(Rec.FieldNo("Probability %"));
                    end;
                }
                field(closeOpportunityCode; Rec."Close Opportunity Code") { }
            }
        }
    }
    var
        TempFieldSet: Record Field temporary;

    trigger OnNewRecord(BelowxRec: Boolean)
    var
        EntryNo: Integer;
        OpportunityEntryInserted: Record "Opportunity Entry";
        Opportunity: Record Opportunity;
    begin
        // Heredar el Sales Cycle Code de la oportunidad
        if Opportunity.Get(Rec."Opportunity No.") then
            Rec."Sales Cycle Code" := Opportunity."Sales Cycle Code";
        //Heredar el contacto persona y empresa de la oportunidad
        Rec."Contact Company No." := Opportunity."Contact Company No.";
        Rec."Contact No." := Opportunity."Contact No.";
        //Heredar el vendedor/organizador de la oportunidad
        Rec."Salesperson Code" := Opportunity."Salesperson Code";
        //Heredar la campaña de la oportunidad
        Rec."Campaign No." := Opportunity."Campaign No.";
        //Heredar el código divisa de la oportunidad si no tiene
        if Rec."Currency Code" <> Opportunity."Currency Code" then
            Rec."Currency Code" := Opportunity."Currency Code";
        // Numeración del registro
        EntryNo := OpportunityEntryInserted.GetLastEntryNo();
        // Desactivar la etapa anterior
        OpportunityEntryInserted.SetCurrentKey(Active, "Opportunity No.");
        OpportunityEntryInserted.SetRange(Active, true);
        OpportunityEntryInserted.SetRange("Opportunity No.", Rec."Opportunity No.");
        if OpportunityEntryInserted.FindFirst() then begin
            OpportunityEntryInserted.Active := false;
            OpportunityEntryInserted."Days Open" := Rec."Date of Change" - OpportunityEntryInserted."Date of Change";
            OpportunityEntryInserted.Modify();
        end;

        //Determinar el Nro de Movimiento
        Rec."Entry No." := EntryNo + 1;
        //Cada movimiento de oportunidad nuevo es el único activo
        Rec.Active := true;

        //Pruebas
        Rec."Calcd. Current Value (ACY)" := 2412.00;
        Rec."Chances of Success %" := 77;
        Rec."Probability %" := 11;
    end;

    local procedure RegisterFieldSet(FieldNumber: Integer)
    begin
        if not TempFieldSet.Get(Database::Customer, FieldNumber) then begin
            TempFieldSet.Init();
            TempFieldSet.TableNo := Database::Customer;
            TempFieldSet."No." := FieldNumber;
            TempFieldSet.Insert();
        end;
    end;
}