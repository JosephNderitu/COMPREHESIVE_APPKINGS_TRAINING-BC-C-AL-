table 50104 "Academic Year"
{
    Caption = 'Academic Year';
    DataClassification = CustomerContent;
    LookupPageId = "Academic Year List";
    DrillDownPageId = "Academic Year List";

    fields
    {
        field(1; Code; Code[10])
        {
            Caption = 'Code';
            NotBlank = true;
        }
        field(2; Description; Text[100])
        {
            Caption = 'Description';
        }
        field(3; Blocked; Boolean)
        {
            Caption = 'Blocked';
        }
    }

    keys
    {
        key(pk; Code)
        {
            Clustered = true;
        }
    }

    fieldgroups
    {
        // Add changes to field groups here
        fieldgroup(DropDown; Code, Description)
        {
        }
    }

}