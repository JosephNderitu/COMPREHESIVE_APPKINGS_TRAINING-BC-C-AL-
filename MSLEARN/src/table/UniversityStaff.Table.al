table 50110 "University Staff"
{
    Caption = 'University Staff';
    DataClassification = CustomerContent;
    LookupPageId = "University Staff";
    DrillDownPageId = "University Staff";

    fields
    {
        field(1; "User ID"; Code[50])
        {
            Caption = 'User ID';
            NotBlank = true;
        }
        field(2; Name; Text[100])
        {
            Caption = 'Name';
        }
        field(3; "Is Lecturer"; Boolean)
        {
            Caption = 'Lecturer';
        }
        field(4; "Is Registrar"; Boolean)
        {
            Caption = 'Registrar';
        }
    }

    keys
    {
        key(PK; "User ID")
        {
            Clustered = true;
        }
    }
}