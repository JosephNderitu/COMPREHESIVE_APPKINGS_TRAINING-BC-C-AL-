page 50120 "Programme List"
{
    Caption = 'Programmes';
    PageType = List;
    SourceTable = Programme;
    CardPageId = "Programme Card";
    ApplicationArea = All;
    UsageCategory = Lists;
    Editable = false;

    layout
    {
        area(Content)
        {
            repeater(Group)
            {
                field(Code; Rec.Code)
                {
                    ToolTip = 'Specifies the programme code.';
                }
                field(Name; Rec.Name)
                {
                    ToolTip = 'Specifies the programme name.';
                }
                field(Blocked; Rec.Blocked)
                {
                    ToolTip = 'Specifies whether the programme is closed to new students.';
                }
            }
        }
    }
}