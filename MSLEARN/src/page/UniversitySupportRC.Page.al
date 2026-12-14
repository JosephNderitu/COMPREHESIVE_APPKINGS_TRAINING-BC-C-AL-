using Microsoft.Sales.Document;
using Microsoft.Sales.History;
using Microsoft.Sales.Receivables;
using Microsoft.Sales.Customer;

page 50128 "University Support RC"
{
    Caption = 'University Support';
    PageType = RoleCenter;

    layout
    {
        area(RoleCenter)
        {
            part(Activities; "University Support Activities")
            {
                ApplicationArea = All;
            }
        }
    }

    actions
    {
        area(Creation)
        {
            action(NewStudent)
            {
                ApplicationArea = All;
                Caption = 'New Student';
                ToolTip = 'Registers a new student.';
                RunObject = page "Student Card";
                RunPageMode = Create;
            }
            action(NewFeeStructure)
            {
                ApplicationArea = All;
                Caption = 'New Fee Structure';
                ToolTip = 'Starts a fee structure for a programme and academic year.';
                RunObject = page "Fee Structure Card";
                RunPageMode = Create;
            }
        }
        area(Sections)
        {
            group(StudentRecords)
            {
                Caption = 'Student Records';

                action(StudentsList)
                {
                    ApplicationArea = All;
                    Caption = 'Students';
                    ToolTip = 'Opens the list of students.';
                    RunObject = page "Student List";
                }
                action(EnrolmentsList)
                {
                    ApplicationArea = All;
                    Caption = 'Student Enrolments';
                    ToolTip = 'Opens all enrolments.';
                    RunObject = page StudentCourseList;
                }
            }
            group(AcademicSetup)
            {
                Caption = 'Academics';

                action(CoursesList)
                {
                    ApplicationArea = All;
                    Caption = 'Courses';
                    ToolTip = 'Opens the list of courses.';
                    RunObject = page CourseList;
                }
                action(ProgrammesList)
                {
                    ApplicationArea = All;
                    Caption = 'Programmes';
                    ToolTip = 'Opens the list of programmes.';
                    RunObject = page "Programme List";
                }
                action(AcademicYearsList)
                {
                    ApplicationArea = All;
                    Caption = 'Academic Years';
                    ToolTip = 'Opens the list of academic years.';
                    RunObject = page "Academic Year List";
                }
            }
            group(FeeManagement)
            {
                Caption = 'Fee Management';

                action(FeeStructuresList)
                {
                    ApplicationArea = All;
                    Caption = 'Fee Structures';
                    ToolTip = 'Opens the fee structures.';
                    RunObject = page "Fee Structure List";
                }
                action(FeeQuotesList)
                {
                    ApplicationArea = All;
                    Caption = 'Fee Quotes';
                    ToolTip = 'Opens the quotes created for students.';
                    RunObject = page "Sales Quotes";
                    RunPageView = where("Student No." = filter(<> ''));
                }
                action(FeeOrdersList)
                {
                    ApplicationArea = All;
                    Caption = 'Fee Orders';
                    ToolTip = 'Opens the orders created for students.';
                    RunObject = page "Sales Order List";
                    RunPageView = where("Student No." = filter(<> ''));
                }
                action(FeeInvoicesList)
                {
                    ApplicationArea = All;
                    Caption = 'Posted Fee Invoices';
                    ToolTip = 'Opens the posted fee invoices.';
                    RunObject = page "Posted Sales Invoices";
                    RunPageView = where("Student No." = filter(<> ''));
                }
                action(LedgerEntriesList)
                {
                    ApplicationArea = All;
                    Caption = 'Customer Ledger Entries';
                    ToolTip = 'Opens the customer ledger entries.';
                    RunObject = page "Customer Ledger Entries";
                }
            }
            group(UniversitySetupGroup)
            {
                Caption = 'Setup';

                action(UniSetup)
                {
                    ApplicationArea = All;
                    Caption = 'University Setup';
                    ToolTip = 'Opens the university setup: numbering, the student customer template and result rules.';
                    RunObject = page "University Setup";
                }
                action(GradeBandsSetup)
                {
                    ApplicationArea = All;
                    Caption = 'Grade Bands';
                    ToolTip = 'Opens the grade scale.';
                    RunObject = page "Grade Bands";
                }
                action(AcademicYearsSetup)
                {
                    ApplicationArea = All;
                    Caption = 'Academic Years';
                    ToolTip = 'Opens the academic years.';
                    RunObject = page "Academic Year List";
                }
                action(ProgrammesSetup)
                {
                    ApplicationArea = All;
                    Caption = 'Programmes';
                    ToolTip = 'Opens the programmes.';
                    RunObject = page "Programme List";
                }
                action(StaffSetup)
                {
                    ApplicationArea = All;
                    Caption = 'University Staff';
                    ToolTip = 'Opens the lecturers and registrars.';
                    RunObject = page "University Staff";
                }
                action(AllocationsSetup)
                {
                    ApplicationArea = All;
                    Caption = 'Course Allocations';
                    ToolTip = 'Opens the allocation of lecturers to courses.';
                    RunObject = page "Course Allocations";
                }
                action(CustomerTemplatesSetup)
                {
                    ApplicationArea = All;
                    Caption = 'Customer Templates';
                    ToolTip = 'Opens the customer templates, including the student template.';
                    RunObject = page "Customer Templ. List";
                }
            }
        }
    }
}