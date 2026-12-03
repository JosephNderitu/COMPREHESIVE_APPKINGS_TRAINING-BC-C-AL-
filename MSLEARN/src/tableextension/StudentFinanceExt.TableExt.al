using Microsoft.Sales.Customer;

tableextension 50100 "Student Finance Ext" extends Student
{
    fields
    {
        field(50120; "Programme Code"; Code[20])
        {
            Caption = 'Programme Code';
            DataClassification = CustomerContent;
            TableRelation = Programme;

            trigger OnValidate()
            var
                Programme: Record Programme;
            begin
                if "Programme Code" = '' then
                    exit;
                Programme.Get("Programme Code");
                Programme.TestField(Blocked, false);
            end;
        }
        field(50121; "Customer No."; Code[20])
        {
            Caption = 'Customer No.';
            DataClassification = CustomerContent;
            TableRelation = Customer;
            Editable = false;
        }
    }
}