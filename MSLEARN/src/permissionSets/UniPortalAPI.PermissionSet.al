permissionset 50100 UniPortalPermission
{
    Assignable = true;
    Caption = 'University Portal API';

    Permissions =
        tabledata Student = RM,
        tabledata StudentCourseTable = R,
        tabledata CourseTable = R,
        tabledata "University Setup" = R,
        tabledata "Cust. Ledger Entry" = R,
        tabledata "Detailed Cust. Ledg. Entry" = R,
        tabledata Customer = R,
        page "Student Finance API" = X,
        page "Student Ledger API" = X,
        codeunit "Student Portal API" = X,
        codeunit "Student Portal Mgt" = X,
        page StudentApiPage = X,
        page StudentCourseApiPage = X;



}