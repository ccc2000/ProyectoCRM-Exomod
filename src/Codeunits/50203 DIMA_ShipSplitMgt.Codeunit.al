codeunit 50203 "DIMA Ship Split Mgt"
{
    procedure PrepareShipment(OrderNo: Code[20]; LocationCode: Code[10]; QtyToShip: Decimal)
    var
        SalesHeader: Record "Sales Header";
        SalesLine: Record "Sales Line";
        Location: Record Location;
        ReleaseSalesDoc: Codeunit "Release Sales Document";
        TotalPending: Decimal;
    begin
        if OrderNo = '' then
            Error('orderNo is required.');
        if not SalesHeader.Get(SalesHeader."Document Type"::Order, OrderNo) then
            Error('Order %1 not found.', OrderNo);
        if QtyToShip <= 0 then
            Error('quantity must be greater than zero.');
        if not Location.Get(LocationCode) then
            Error('Location %1 not found.', LocationCode);

        SalesLine.SetRange("Document Type", SalesHeader."Document Type");
        SalesLine.SetRange("Document No.", SalesHeader."No.");
        SalesLine.SetRange(Type, SalesLine.Type::Item);

        // Suma lo que falta por enviar en todo el pedido.
        if SalesLine.FindSet() then
            repeat
                TotalPending += SalesLine."Outstanding Quantity";
            until SalesLine.Next() = 0;

        if TotalPending <= 0 then
            Error('Order %1 has nothing pending to ship.', OrderNo);
        if QtyToShip > TotalPending then
            Error('Order %1 only has %2 pending to ship.', OrderNo, TotalPending);

        // BC solo deja cambiar lineas con el pedido Abierto.
        if SalesHeader.Status = SalesHeader.Status::Released then
            ReleaseSalesDoc.PerformManualReopen(SalesHeader);

        // Se limpia la cantidad a enviar para mandar solo esta remision.
        ClearQtyToShip(SalesHeader);

        // Caso 1: ya hay una linea de ese almacen con pendiente.
        SalesLine.SetRange("Location Code", LocationCode);
        SalesLine.SetFilter("Outstanding Quantity", '>0');
        if SalesLine.FindFirst() then begin
            if QtyToShip > SalesLine."Outstanding Quantity" then
                Error('Location %1 only has %2 pending on order %3.', LocationCode, SalesLine."Outstanding Quantity", OrderNo);
            SetQtyToShip(SalesLine, QtyToShip);
            exit;
        end;

        // No hay linea de ese almacen: se busca una linea con pendiente suficiente.
        SalesLine.SetRange("Location Code");
        SalesLine.SetFilter("Outstanding Quantity", '>=%1', QtyToShip);
        if not SalesLine.FindFirst() then
            Error('No single line of order %1 has %2 pending. Ship it from the location of each line.', OrderNo, QtyToShip);

        // Caso 2: la linea no ha enviado nada, solo se cambia el almacen.
        if SalesLine."Quantity Shipped" = 0 then begin
            SalesLine.Validate("Location Code", LocationCode);
            SalesLine.Modify(true);
            SetQtyToShip(SalesLine, QtyToShip);
            exit;
        end;

        // Caso 3: la linea ya envio algo, hay que dividirla.
        SplitLine(SalesLine, LocationCode, QtyToShip);
    end;

    local procedure ClearQtyToShip(SalesHeader: Record "Sales Header")
    var
        SalesLine: Record "Sales Line";
    begin
        SalesLine.SetRange("Document Type", SalesHeader."Document Type");
        SalesLine.SetRange("Document No.", SalesHeader."No.");
        SalesLine.SetFilter("Qty. to Ship", '<>0');
        if SalesLine.FindSet(true) then
            repeat
                SalesLine.Validate("Qty. to Ship", 0);
                SalesLine.Modify(true);
            until SalesLine.Next() = 0;
    end;

    local procedure SetQtyToShip(var SalesLine: Record "Sales Line"; QtyToShip: Decimal)
    begin
        // Se relee la linea para trabajar con su version actual.
        SalesLine.Get(SalesLine."Document Type", SalesLine."Document No.", SalesLine."Line No.");
        SalesLine.Validate("Qty. to Ship", QtyToShip);
        SalesLine.Modify(true);
    end;

    local procedure SplitLine(var SourceLine: Record "Sales Line"; LocationCode: Code[10]; QtyToShip: Decimal)
    var
        NewLine: Record "Sales Line";
        LastLine: Record "Sales Line";
        Pending: Decimal;
        NextLineNo: Integer;
    begin
        Pending := SourceLine."Outstanding Quantity";

        LastLine.SetRange("Document Type", SourceLine."Document Type");
        LastLine.SetRange("Document No.", SourceLine."Document No.");
        if LastLine.FindLast() then
            NextLineNo := LastLine."Line No." + 10000
        else
            NextLineNo := 10000;

        // La linea vieja baja a lo que ya se envio.
        SourceLine.Get(SourceLine."Document Type", SourceLine."Document No.", SourceLine."Line No.");
        SourceLine.Validate(Quantity, SourceLine."Quantity Shipped");
        SourceLine.Modify(true);

        // La linea nueva lleva lo que falta, con el otro almacen.
        NewLine.Init();
        NewLine."Document Type" := SourceLine."Document Type";
        NewLine."Document No." := SourceLine."Document No.";
        NewLine."Line No." := NextLineNo;
        NewLine.Insert(true);

        NewLine.Validate(Type, SourceLine.Type);
        NewLine.Validate("No.", SourceLine."No.");
        NewLine.Validate("Location Code", LocationCode);
        NewLine.Validate("Unit of Measure Code", SourceLine."Unit of Measure Code");
        // Se copia el IVA antes del precio para que el precio no cambie.
        NewLine.Validate("VAT Prod. Posting Group", SourceLine."VAT Prod. Posting Group");
        NewLine.Validate(Quantity, Pending);
        NewLine.Validate("Unit Price", SourceLine."Unit Price");
        NewLine.Validate("Line Discount %", SourceLine."Line Discount %");
        NewLine."Shipment Date" := SourceLine."Shipment Date";
        NewLine."Description 2" := SourceLine."Description 2";
        // Se copian las dimensiones de la linea vieja.
        NewLine.Validate("Dimension Set ID", SourceLine."Dimension Set ID");
        NewLine.Modify(true);

        SetQtyToShip(NewLine, QtyToShip);
    end;
}
