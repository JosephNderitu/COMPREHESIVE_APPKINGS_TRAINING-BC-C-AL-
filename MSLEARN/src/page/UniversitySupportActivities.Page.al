using Microsoft.Sales.Document;
page 50127 "University Support Activities"
{
    Caption = 'Activities';
    PageType = CardPart;
    SourceTable = "University Cue";
    RefreshOnActivate = true;

    layout
    {
        area(Content)
        {
            cuegroup(Students)
            {
                Caption = 'Students';

                field("Active Students"; Rec."Active Students")
                {
                    ApplicationArea = All;
                    DrillDownPageId = "Student List";
                    ToolTip = 'Specifies the number of students whose status is Active.';
                }
                field(Applicants; Rec.Applicants)
                {
                    ApplicationArea = All;
                    DrillDownPageId = "Student List";
                    ToolTip = 'Specifies the number of applicants waiting to be admitted.';
                }
                field("Suspended Students"; Rec."Suspended Students")
                {
                    ApplicationArea = All;
                    DrillDownPageId = "Student List";
                    ToolTip = 'Specifies the number of suspended students.';
                }
                field("Students Without Fee Account"; Rec."Students Without Fee Account")
                {
                    ApplicationArea = All;
                    DrillDownPageId = "Student List";
                    ToolTip = 'Specifies the students who are not yet linked to a customer, so they cannot be invoiced.';
                }
            }
            cuegroup(Fees)
            {
                Caption = 'Fees';

                field("Draft Fee Structures"; Rec."Draft Fee Structures")
                {
                    ApplicationArea = All;
                    DrillDownPageId = "Fee Structure List";
                    ToolTip = 'Specifies the fee structures still being prepared.';
                }
                field("Open Fee Quotes"; Rec."Open Fee Quotes")
                {
                    ApplicationArea = All;
                    DrillDownPageId = "Sales Quotes";
                    ToolTip = 'Specifies the fee quotes that have not yet become orders.';
                }
                field("Fee Orders to Post"; Rec."Fee Orders to Post")
                {
                    ApplicationArea = All;
                    DrillDownPageId = "Sales Order List";
                    ToolTip = 'Specifies the fee orders that have not yet been invoiced.';
                }
            }
            cuegroup(Portal)
            {
                Caption = 'Student Portal';

                field("Portal Accounts Enabled"; Rec."Portal Accounts Enabled")
                {
                    ApplicationArea = All;
                    DrillDownPageId = "Student List";
                    ToolTip = 'Specifies the number of students who can sign in to the portal.';
                }
            }
            cuegroup(Results)
            {
                Caption = 'Results';

                field("Results Pending Approval"; Rec."Results Pending Approval")
                {
                    ApplicationArea = All;
                    DrillDownPageId = StudentCourseList;
                    ToolTip = 'Specifies the results waiting for the registrar to approve.';
                }
                field("Supplementary Pending"; Rec."Supplementary Pending")
                {
                    ApplicationArea = All;
                    DrillDownPageId = StudentCourseList;
                    ToolTip = 'Specifies the supplementary results waiting for the registrar to approve.';
                }
            }
        }
    }

    trigger OnOpenPage()
    begin
        Rec.Reset();
        if not Rec.Get() then begin
            Rec.Init();
            Rec.Insert();
        end;
    end;
}