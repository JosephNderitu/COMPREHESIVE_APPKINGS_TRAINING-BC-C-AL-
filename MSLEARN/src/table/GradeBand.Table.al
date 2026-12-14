table 50109 "Grade Band"
{
    Caption = 'Grade Band';
    DataClassification = CustomerContent;

    fields
    {
        field(1; "Min Mark"; Decimal)
        {
            Caption = 'Min Mark';
            MinValue = 0;
            MaxValue = 100;
            DecimalPlaces = 0 : 2;
        }
        field(2; Grade; Code[10])
        {
            Caption = 'Grade';
            NotBlank = true;
        }
        field(3; Description; Text[100])
        {
            Caption = 'Description';
        }
        field(4; "Grade Points"; Decimal)
        {
            Caption = 'Grade Point';
            MinValue = 0;
            MaxValue = 4;
            DecimalPlaces = 0 : 2;
        }
        field(5; Passed; Boolean)
        {
            Caption = 'Passed';
        }
    }

    keys
    {
        key(PK; "Min Mark")
        {
            Clustered = true;
        }
    }

    fieldgroups
    {
        // Add changes to field groups here
    }

    var
        myInt: Integer;

    trigger OnInsert()
    begin

    end;

    trigger OnModify()
    begin

    end;

    trigger OnDelete()
    begin

    end;

    trigger OnRename()
    begin

    end;

}