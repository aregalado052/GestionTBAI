tableextension 50331 "SIH TBAI Control" extends "Sales Invoice Header"
{
    fields
    {
        field(50300; "Exclude from TBAI"; Boolean)
        {
            Caption = 'Excluir de TBAI';
            DataClassification = ToBeClassified;
        }
    }
}

tableextension 50271 "PIH TBAI Control" extends "Purch. Inv. Header"
{
    fields
    {
        field(50211; "Exclude from TBAI"; Boolean)
        {
            Caption = 'Excluir de TBAI';
            DataClassification = ToBeClassified;
        }
    }
}
