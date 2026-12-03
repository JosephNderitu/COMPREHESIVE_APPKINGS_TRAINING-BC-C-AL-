page 50122 "Fee Structure Subform"
{
    Caption = 'Fee Lines';
    PageType = ListPart;
    SourceTable = "Fee Structure Line";
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            repeater(Group)
            {
                Editable = IsEditable;

                field("Item No."; Rec."Item No.")
                {
                    ToolTip = 'Specifies the service item sold to the student.';
                }
                field(Description; Rec.Description)
                {
                    ToolTip = 'Specifies what the student is charged for.';
                }
                field("Applies To"; Rec."Applies To")
                {
                    ToolTip = 'Specifies whether the fee applies to all students or only hostel residents.';
                }
                field(Amount; Rec.Amount)
                {
                    ToolTip = 'Specifies the amount charged for this fee.';
                }
            }
        }
    }

    var
        IsEditable: Boolean;

    trigger OnOpenPage()
    begin
        IsEditable := true;
    end;

    procedure SetEditable(NewEditable: Boolean)
    begin
        IsEditable := NewEditable;
    end;
}