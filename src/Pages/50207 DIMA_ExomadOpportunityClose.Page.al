page 50207 "DIMA Exomad Opp Close API"
{
    PageType = API;

    APIPublisher = 'dima';
    APIGroup = 'crm';
    APIVersion = 'v1.0';

    EntityName = 'exomadOpportunityClosure';
    EntitySetName = 'exomadOpportunityClosures';

    SourceTable = Opportunity;
    ODataKeyFields = SystemId;

    InsertAllowed = false;
    ModifyAllowed = false;
    DeleteAllowed = false;

    layout
    {
        area(Content)
        {
            repeater(General)
            {
                field(id; Rec.SystemId) { Editable = false; }
                field(opportunityNo; Rec."No.") { Editable = false; }
                field(description; Rec.Description) { Editable = false; }
                field(status; Rec.Status) { Editable = false; }
                field(salesOrderNo; Rec."Sales Document No.") { Editable = false; }
            }
        }
    }

    [ServiceEnabled]
    procedure closeAsWon(var ActionContext: WebServiceActionContext)
    var
        TempOpportunityEntry: Record "Opportunity Entry" temporary;
        CloseBinder: Codeunit "DIMA API Close Opp Binder";
    begin
        if Rec.Status in [Rec.Status::Won, Rec.Status::Lost] then
            Error('Opportunity %1 is already closed.', Rec."No.");

        // Cierre estándar de BC; el código de Carlos crea el pedido.
        BindSubscription(CloseBinder);
        TempOpportunityEntry.CloseOppFromOpp(Rec);
        TempOpportunityEntry.FinishWizard();
        UnbindSubscription(CloseBinder);

        Rec.Get(Rec."No.");

        // CAMBIO API: copia almacen y dimensiones del cronograma al pedido.
        CopyDeliveryDataToOrder();

        ActionContext.SetObjectType(ObjectType::Page);
        ActionContext.SetObjectId(Page::"DIMA Exomad Opp Close API");
        ActionContext.AddEntityKey(Rec.FieldNo(SystemId), Rec.SystemId);
        ActionContext.SetResultCode(WebServiceActionResultCode::Updated);
    end;

    // CAMBIO API: la linea N del pedido corresponde a la linea N del cronograma.
    local procedure CopyDeliveryDataToOrder()
    var
        DeliveryLine: Record "DIMA Opportunity Delivery";
        SalesLine: Record "Sales Line";
        TempDimSetEntry: Record "Dimension Set Entry" temporary;
        DimMgt: Codeunit DimensionManagement;
        NewDimSetID: Integer;
    begin
        if Rec."Sales Document No." = '' then
            exit;

        DeliveryLine.SetRange("Opportunity No.", Rec."No.");
        SalesLine.SetRange("Document Type", SalesLine."Document Type"::Order);
        SalesLine.SetRange("Document No.", Rec."Sales Document No.");

        if not DeliveryLine.FindSet() then
            exit;
        if not SalesLine.FindSet() then
            exit;

        repeat
            if DeliveryLine."DIMA Location Code" <> '' then
                SalesLine.Validate("Location Code", DeliveryLine."DIMA Location Code");

            // Parte de las dimensiones que ya tenga la linea.
            TempDimSetEntry.Reset();
            TempDimSetEntry.DeleteAll();
            DimMgt.GetDimensionSet(TempDimSetEntry, SalesLine."Dimension Set ID");
            SetDimension(TempDimSetEntry, SalesLine."Dimension Set ID", 'SUCURSAL', DeliveryLine."DIMA Sucursal");
            SetDimension(TempDimSetEntry, SalesLine."Dimension Set ID", 'AREA-NEG', DeliveryLine."DIMA Area Negocio");
            SetDimension(TempDimSetEntry, SalesLine."Dimension Set ID", 'PARTIDA-PRESUPUESTO', DeliveryLine."DIMA Partida Presupuesto");

            TempDimSetEntry.Reset();
            NewDimSetID := DimMgt.GetDimensionSetID(TempDimSetEntry);
            if NewDimSetID <> SalesLine."Dimension Set ID" then
                SalesLine.Validate("Dimension Set ID", NewDimSetID);

            SalesLine.Modify(true);
        until (DeliveryLine.Next() = 0) or (SalesLine.Next() = 0);
    end;

    local procedure SetDimension(var TempDimSetEntry: Record "Dimension Set Entry" temporary; DimSetID: Integer; DimCode: Code[20]; ValueCode: Code[20])
    begin
        // Si el cronograma no trae valor, no se toca la dimension.
        if ValueCode = '' then
            exit;

        TempDimSetEntry.Reset();
        TempDimSetEntry.SetRange("Dimension Code", DimCode);
        if TempDimSetEntry.FindFirst() then
            TempDimSetEntry.Delete();
        TempDimSetEntry.Reset();

        TempDimSetEntry.Init();
        TempDimSetEntry."Dimension Set ID" := DimSetID;
        TempDimSetEntry."Dimension Code" := DimCode;
        TempDimSetEntry.Validate("Dimension Value Code", ValueCode);
        TempDimSetEntry.Insert();
    end;
}
