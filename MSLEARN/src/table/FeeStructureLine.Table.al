using Microsoft.Inventory.Item;

table 50107 "Fee Structure Line"
{
    Caption = 'Fee Structure Line';
    DataClassification = CustomerContent;

    fields
    {
        field(1; "Programme Code"; Code[20])
        {
            Caption = 'Programme Code';
        }
        field(2; "Academic Year Code"; Code[10])
        {
            Caption = 'Academic Year';
        }
        field(3; "Line No."; Integer)
        {
            Caption = 'Line No.';
        }
        field(4; "Item No."; Code[20])
        {
            Caption = 'Service';
            TableRelation = Item where(Type = const(Service));

            trigger OnValidate()
            var
                Item: Record Item;
            begin
                if "Item No." = '' then begin
                    Description := '';
                    exit;
                end;
                Item.Get("Item No.");
                Item.TestField(Blocked, false);
                Description := Item.Description;
            end;
        }
        field(5; Description; Text[100])
        {
            Caption = 'Description';
        }
        field(6; Amount; Decimal)
        {
            Caption = 'Amount';
            MinValue = 0;
            DecimalPlaces = 2 : 2;
        }
        field(7; "Applies To"; Enum "Fee Applicability")
        {
            Caption = 'Applies To';
        }
    }

    keys
    {
        key(PK; "Programme Code", "Academic Year Code", "Line No.")
        {
            Clustered = true;
        }
    }

    trigger OnInsert()
    var
        FeeLine: Record "Fee Structure Line";
    begin
        TestStatusDraft();
        if "Line No." = 0 then begin
            FeeLine.SetRange("Programme Code", "Programme Code");
            FeeLine.SetRange("Academic Year Code", "Academic Year Code");
            if FeeLine.FindLast() then
                "Line No." := FeeLine."Line No." + 10000
            else
                "Line No." := 10000;
        end;
    end;

    trigger OnModify()
    begin
        TestStatusDraft();
    end;

    trigger OnDelete()
    begin
        TestStatusDraft();
    end;

    local procedure TestStatusDraft()
    var
        FeeHeader: Record "Fee Structure Header";
    begin
        FeeHeader.Get("Programme Code", "Academic Year Code");
        FeeHeader.TestField(Status, FeeHeader.Status::Draft);
    end;
}