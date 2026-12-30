page 50205 "DIMA Oportunities API"
{
    PageType = API;

    APIPublisher = 'dima';
    APIGroup = 'crm';
    APIVersion = 'v1.0';

    EntityName = 'opportunity';
    EntitySetName = 'opportunities';

    DelayedInsert = true;

    SourceTable = Opportunity;
    ODataKeyFields = SystemId;

    InsertAllowed = true;
    ModifyAllowed = true;
    DeleteAllowed = false;

    layout
    {
        area(Content)
        {
            repeater(General)
            {
                field(id; Rec.SystemId) { Editable = false; }
                field(no; Rec."No.") { Editable = false; }
                field(creationDate; Rec."Creation Date") { Editable = false; }
                field(description; Rec."Description")
                {
                    trigger OnValidate()
                    begin
                        // RegisterFieldSet(Rec.FieldNo("Description"));
                    end;
                }
                field(contact; Rec."Contact No.")
                {
                    trigger OnValidate()
                    begin
                        if Rec.Status in [Rec.Status::Won, Rec.Status::Lost] then
                            Error('Actual: %1 ; Anterior: %2', Rec."Contact No.", xRec."Contact No.");
                        // RegisterFieldSet(Rec.FieldNo("Contact No."));
                    end;
                }
                field(status; Rec."Status") { }
                field(salespersonCode; Rec."Salesperson Code")
                {
                    trigger OnValidate()
                    begin
                        if Rec.Status in [Rec.Status::Won, Rec.Status::Lost] then
                            Error('Actual: %1 ; Anterior: %2', Rec."Salesperson Code", xRec."Salesperson Code");
                        // RegisterFieldSet(Rec.FieldNo("Salesperson Code"));
                    end;
                }
                field(closed; Rec.Closed) { Editable = false; }
                field(dateClosed; Rec."Date Closed") { Editable = false; }
                field(salespersonName; Rec."Salesperson Name") { Editable = false; }
                field(estimatedClosingDate; Rec."Estimated Closing Date") { Editable = false; }
                field(estimatedValueACY; Rec."Estimated Value (ACY)") { Editable = false; }
                field(calculatedCurrentValueACY; Rec."Calcd. Current Value (ACY)") { Editable = false; }
                field(systemCreatedAt; Rec.SystemCreatedAt) { Editable = false; }
                field(lastModifiedDateTime; Rec.SystemModifiedAt) { Editable = false; }
                field(SalesCycle; Rec."Sales Cycle Code") { }
                part(OpportunityEntries; "DIMA Oportunity Entry API")
                {
                    EntityName = 'opportunityEntry';
                    EntitySetName = 'opportunitiesEntries';
                    SubPageLink =
                        "Opportunity No." = field("No.");
                }
            }
        }
    }

    var
        TempFieldSet: Record Field temporary;

    // local procedure RegisterFieldSet(FieldNumber: Integer)
    // begin
    //     if not TempFieldSet.Get(Database::Opportunity, FieldNumber) then begin
    //         TempFieldSet.Init();
    //         TempFieldSet.TableNo := Database::Contact;
    //         TempFieldSet."No." := FieldNumber;
    //         TempFieldSet.Insert();
    //     end;
    // end;

    trigger OnNewRecord(BelowxRec: Boolean)
    begin
        Rec.SetDefaultSalesCycle();
    end;

    trigger OnInsertRecord(BelowxRec: Boolean): Boolean
    begin
        // if not TempFieldSet.Get(Database::Customer, Rec.FieldNo(Description)) then
        //     Error('Description is required.');
        // if not TempFieldSet.Get(Database::Customer, Rec.FieldNo("Contact No.")) then
        //     Error('Contact is required.');
        exit(true);
    end;

}