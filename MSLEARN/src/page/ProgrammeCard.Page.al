page 50121 "Programme Card"
{
    Caption = 'Programme Card';
    PageType = Card;
    SourceTable = Programme;
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            group(General)
            {
                Caption = 'General';

                field(Code; Rec.Code)
                {
                    ToolTip = 'Specifies the programme code.';
                    ShowMandatory = true;
                }
                field(Name; Rec.Name)
                {
                    ToolTip = 'Specifies the programme name.';
                    ShowMandatory = true;
                }
                field(Blocked; Rec.Blocked)
                {
                    ToolTip = 'Specifies whether the programme is closed to new students.';
                }
            }
        }
    }
}