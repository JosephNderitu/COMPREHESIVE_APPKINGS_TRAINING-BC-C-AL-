page 50123 "Fee Structure Card"
{
    Caption = 'Fee Structure';
    PageType = Document;
    SourceTable = "Fee Structure Header";
    ApplicationArea = All;
    DelayedInsert = true;

    layout
    {
        area(Content)
        {
            group(General)
            {
                Caption = 'General';

                field("Programme Code"; Rec."Programme Code")
                {
                    ToolTip = 'Specifies the programme this fee structure is for.';
                    ShowMandatory = true;
                    Editable = KeyEditable;
                }
                field("Programme Name"; Rec."Programme Name")
                {
                    ToolTip = 'Specifies the name of the programme.';
                    Editable = false;
                }
                field("Academic Year Code"; Rec."Academic Year Code")
                {
                    ToolTip = 'Specifies the academic year the fees are charged for.';
                    ShowMandatory = true;
                    Editable = KeyEditable;
                }
                field(Description; Rec.Description)
                {
                    ToolTip = 'Specifies a description of the fee structure.';
                }
                field(Status; Rec.Status)
                {
                    ToolTip = 'Specifies whether the structure is still being prepared or is approved for use.';
                    Editable = false;
                }
                field("Total Amount"; Rec."Total Amount")
                {
                    ToolTip = 'Specifies the total of all fee lines.';
                    Editable = false;
                }
            }
            group(Approval)
            {
                Caption = 'Approval';

                field("Approved By"; Rec."Approved By")
                {
                    ToolTip = 'Specifies who approved the fee structure.';
                    Editable = false;
                }
                field("Approved On"; Rec."Approved On")
                {
                    ToolTip = 'Specifies when the fee structure was approved.';
                    Editable = false;
                }
            }
            part(Lines; "Fee Structure Subform")
            {
                ApplicationArea = All;
                SubPageLink = "Programme Code" = field("Programme Code"), "Academic Year Code" = field("Academic Year Code");
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Approve)
            {
                ApplicationArea = All;
                Caption = 'Approve';
                ToolTip = 'Approves the fee structure so that quotes can use it.';
                Enabled = Rec.Status = Rec.Status::Draft;

                trigger OnAction()
                var
                    FeeMgt: Codeunit "Fee Structure Mgt";
                begin
                    FeeMgt.Approve(Rec);
                    CurrPage.Update(false);
                end;
            }
            action(Reopen)
            {
                ApplicationArea = All;
                Caption = 'Reopen';
                ToolTip = 'Returns the fee structure to draft so it can be edited.';
                Enabled = Rec.Status = Rec.Status::Approved;

                trigger OnAction()
                var
                    FeeMgt: Codeunit "Fee Structure Mgt";
                begin
                    FeeMgt.Reopen(Rec);
                    CurrPage.Update(false);
                end;
            }
        }
    }

    var
        KeyEditable: Boolean;

    trigger OnNewRecord(BelowxRec: Boolean)
    begin
        KeyEditable := true;
    end;

    trigger OnAfterGetCurrRecord()
    begin
        KeyEditable := (Rec."Programme Code" = '') or (Rec."Academic Year Code" = '');
        CurrPage.Lines.Page.SetEditable(Rec.Status = Rec.Status::Draft);
    end;
}