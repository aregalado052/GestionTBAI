page 50305 "Lista Documentos TBAI"
{
    PageType = List;
    SourceTable = "GBS Documentos TBAI";
    ApplicationArea = All;
    UsageCategory = Lists;

    ModifyAllowed = true;
    InsertAllowed = false;
    DeleteAllowed = true;

    layout
    {
        area(content)
        {
            repeater(Group)
            {
                field("NMov"; Rec."NMov") { ApplicationArea = All; Editable = false; }
                field("Documento"; Rec."Documento") { ApplicationArea = All; Editable = false; }
                field("Fecha"; Rec."Fecha") { ApplicationArea = All; Editable = false; }

                // 👇 MOSTRAR directamente lo que hay en la TABLA (sin calcular)
                field("Base"; Rec."Base")
                {
                    ApplicationArea = All;
                    Editable = false;
                    DecimalPlaces = 0 : 2;
                    DrillDown = true;
                    ToolTip = 'Total Base guardado. Click para ver/editar líneas.';
                    trigger OnDrillDown()
                    begin
                        OpenLinesAndRecalcIfNeeded();
                    end;
                }
                field("Cuota"; Rec."Cuota")
                {
                    ApplicationArea = All;
                    Editable = false;
                    DecimalPlaces = 0 : 2;
                    DrillDown = true;
                    ToolTip = 'Total Cuota guardado. Click para ver/editar líneas.';
                    trigger OnDrillDown()
                    begin
                        OpenLinesAndRecalcIfNeeded();
                    end;
                }
                field("Cuota deducible"; Rec."Cuota deducible")
                {
                    ApplicationArea = All;
                    Editable = false;
                    DecimalPlaces = 0 : 2;
                    DrillDown = true;
                    ToolTip = 'Total Cuota deducible guardado. Click para ver/editar líneas.';
                    trigger OnDrillDown()
                    begin
                        OpenLinesAndRecalcIfNeeded();
                    end;
                }
                field("Estado envío"; Rec."Estado envío") { ApplicationArea = All; Editable = true; }
                field("Timestamp presentación"; Rec."Timestamp presentación") { ApplicationArea = All; Editable = true; }
                field("Timestamp cuadre"; Rec."Timestamp cuadre") { ApplicationArea = All; Editable = true; }

                field("Factura Corregida"; Rec."Factura corregida") { ApplicationArea = All; Editable = true; }
            }
        }
    }

    actions
    {
        area(processing)
        {
            action(EditarLineas)
            {
                ApplicationArea = All;
                Caption = 'Editar líneas';
                Image = EditLines;
                Promoted = true;
                PromotedCategory = Process;
                trigger OnAction()
                begin
                    OpenLinesAndRecalcIfNeeded();
                end;
            }
        }
    }

    var
        LinesChanged: Boolean;

    local procedure OpenLinesAndRecalcIfNeeded()
    var
        Lines: Record "GBS Lin. documentos TBAI";
        Result: Action;
    begin
        // Abrimos líneas filtradas por NMov (Code↔Code)
        Lines.Reset();
        Lines.SetRange(NMovDoc, Rec."NMov");

        // Sugerencia: usa RunModal para saber si el usuario interactuó
        Result := PAGE.RunModal(50281, Lines);

        // Recalcula y guarda SI cambió algo. Como no tenemos un "dirty flag" de la subpágina,
        // podemos recalcular siempre al volver (barato y seguro).
        RecalcAndSaveTotals();
        CurrPage.Update(false);
    end;

    local procedure RecalcAndSaveTotals()
    var
        L: Record "GBS Lin. documentos TBAI";
        NewBase: Decimal;
        NewCuota: Decimal;
        NewCuotaDed: Decimal;
    begin
        L.Reset();
        L.SetRange(NMov, Rec."NMov");

        if L.FindSet() then
            repeat
                NewBase += L.Base;
                NewCuota += L.Cuota;
                NewCuotaDed += L."Cuota deducible";
            until L.Next() = 0;

        // Sólo escribimos si hay cambios (evita Modify innecesario)
        if (NewBase <> Rec."Base") or (NewCuota <> Rec."Cuota") or (NewCuotaDed <> Rec."Cuota deducible") then begin
            Rec.Validate("Base", NewBase);
            Rec.Validate("Cuota", NewCuota);
            Rec.Validate("Cuota deducible", NewCuotaDed);
            Rec.Modify(true); // respeta OnModify/OnValidate de la tabla
        end;
    end;
}


page 50306 "Lista Lineas documentos TBAI"
{
    PageType = List;
    SourceTable = "GBS Lin. documentos TBAI"; // tu tabla 88307
    SourceTableTemporary = false; // ¡importante!
    DeleteAllowed = true;         // habilita eliminar
    ModifyAllowed = true;         // opcional
    InsertAllowed = false;        // opcional
    ApplicationArea = All;
    UsageCategory = Lists; // hará que aparezca en la búsqueda

    layout
    {
        area(content)
        {
            repeater(Group)
            {
                field("NMov"; Rec."NMov") { }
                field("NMovDoc"; Rec."NMovDoc") { }
                // agrega más campos que quieras ver
                field("Cantidad"; Rec."Cantidad") { }
                field("Descripcion"; Rec."Descripcion") { }
                field("Base"; Rec."Base") { }
                // agrega más campos que quieras ver
                field("Cuota"; Rec."Cuota") { }

            }
        }
    }
    actions
    {
        area(processing)
        {
            action(DeleteCurrent)
            {
                ApplicationArea = All;
                Caption = 'Eliminar registro';

                trigger OnAction()
                begin
                    Rec.Delete(true); // fuerza borrado del registro actual
                end;
            }
            action(ForceDeleteNoTriggers)
            {
                ApplicationArea = All;
                Caption = 'FORZAR borrado (sin triggers)';
                Image = Delete;
                trigger OnAction()
                begin
                    if not Confirm('Esto omitirá lógica de negocio y validaciones. ¿Continuar?', false) then
                        exit;
                    Rec.Delete(false); // omite OnDelete y suscriptores OnBefore/OnAfter
                    CurrPage.Update(false);
                end;
            }
        }
    }
}




page 50307 "Lista Envios documentos TBAI"
{
    PageType = List;
    SourceTable = "GBS Envios TBAI"; // tu tabla 88307
    SourceTableTemporary = false; // ¡importante!
    DeleteAllowed = true;         // habilita eliminar
    ModifyAllowed = true;         // opcional
    InsertAllowed = false;        // opcional
    ApplicationArea = All;
    UsageCategory = Lists; // hará que aparezca en la búsqueda

    layout
    {
        area(content)
        {
            repeater(Group)
            {
                field("No.mov."; Rec."No. mov.") { }
                field("NMovDoc"; Rec."NMov DocTBAI") { }
                // agrega más campos que quieras ver
                field("Estado envio"; Rec."Estado envío") { }
                field("Codigo Error"; Rec."Codigo Error") { }
                field("Descripcion error"; Rec."Descripcion Error") { }
                // agrega más campos que quieras ver
            }
        }
    }
    actions
    {
        area(processing)
        {
            action(DeleteCurrent)
            {
                ApplicationArea = All;
                Caption = 'Eliminar registro';

                trigger OnAction()
                begin
                    Rec.Delete(true); // fuerza borrado del registro actual
                end;
            }

            action(ForceDeleteNoTriggers)
            {
                ApplicationArea = All;
                Caption = 'FORZAR borrado (sin triggers)';
                Image = Delete;
                trigger OnAction()
                begin
                    if not Confirm('Esto omitirá lógica de negocio y validaciones. ¿Continuar?', false) then
                        exit;
                    Rec.Delete(false); // omite OnDelete y suscriptores OnBefore/OnAfter
                    CurrPage.Update(false);
                end;
            }


        }
    }
}

page 50281 "Líneas Doc. TBAI"
{
    PageType = List;
    SourceTable = "GBS Lin. documentos TBAI";
    ApplicationArea = All;
    UsageCategory = Lists;

    InsertAllowed = false;   // ajusta a tu necesidad
    ModifyAllowed = true;
    DeleteAllowed = false;

    layout
    {
        area(content)
        {
            repeater(Lines)
            {
                field(NMov; Rec.NMov) { ApplicationArea = All; Editable = false; }
                field(NMovDoc; Rec.NMovDoc) { ApplicationArea = All; Editable = false; }
                field(Base; Rec.Base) { ApplicationArea = All; Editable = true; DecimalPlaces = 0 : 2; }
                field(Cuota; Rec.Cuota) { ApplicationArea = All; Editable = true; DecimalPlaces = 0 : 2; }
                field("Cuota deducible"; Rec."Cuota deducible") { ApplicationArea = All; Editable = true; DecimalPlaces = 0 : 2; }
                field("%IVA"; Rec."%IVA") { ApplicationArea = All; Editable = true; DecimalPlaces = 0 : 2; }
                field("%RE"; Rec."%RE") { ApplicationArea = All; Editable = true; DecimalPlaces = 0 : 2; }
            }
        }
    }
}




