page 50124 "Fee Structure List"
{
    Caption = 'Fee Structures';
    PageType = List;
    SourceTable = "Fee Structure Header";
    CardPageId = "Fee Structure Card";
    ApplicationArea = All;
    UsageCategory = Lists;
    Editable = false;

    layout
    {
        area(Content)
        {
            repeater(Group)
            {
                field("Programme Code"; Rec."Programme Code")
                {
                    ToolTip = 'Specifies the programme.';
                }
                field("Programme Name"; Rec."Programme Name")
                {
                    ToolTip = 'Specifies the name of the programme.';
                }
                field("Academic Year Code"; Rec."Academic Year Code")
                {
                    ToolTip = 'Specifies the academic year.';
                }
                field(Status; Rec.Status)
                {
                    ToolTip = 'Specifies whether the structure is a draft or approved.';
                }
                field("Total Amount"; Rec."Total Amount")
                {
                    ToolTip = 'Specifies the total of all fee lines.';
                }
            }
        }
    }
}