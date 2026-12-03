page 50119 "Academic Year List"
{
    Caption = 'Academic Years';
    PageType = List;
    SourceTable = "Academic Year";
    ApplicationArea = All;
    UsageCategory = Lists;

    layout
    {
        area(Content)
        {
            repeater(Group)
            {
                field(Code; Rec.Code)
                {
                    ToolTip = 'Specifies the academic year code, for example 2026/2027.';
                }
                field(Description; Rec.Description)
                {
                    ToolTip = 'Specifies a description of the academic year.';
                }
                field(Blocked; Rec.Blocked)
                {
                    ToolTip = 'Specifies whether the academic year is closed to new use.';
                }
            }
        }
    }
}