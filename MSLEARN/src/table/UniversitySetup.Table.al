using Microsoft.Sales.Customer;
table 50100 "University Setup"
{
    Caption = 'University Setup';
    DataClassification = CustomerContent;

    fields
    {
        field(1; "Primary Key"; Code[10])
        {
            Caption = 'Primary Key';
        }
        field(2; "Student Nos."; Code[20])
        {
            Caption = 'Student Nos.';
            TableRelation = "No. Series";
        }
        field(3; "Student Customer Template"; Code[20])
        {
            Caption = 'Student Customer Template';
            TableRelation = "Customer Templ.";
        }
    }

    keys
    {
        key(PK; "Primary Key")
        {
            Clustered = true;
        }
    }
}