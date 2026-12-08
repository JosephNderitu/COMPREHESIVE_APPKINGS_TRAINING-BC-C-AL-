using Microsoft.Sales.History;

tableextension 50103 "Sales Inv Header Student Ext" extends "Sales Invoice Header"
{
    fields
    {
        field(50130; "Student No."; Code[20])
        {
            Caption = 'Student No.';
            DataClassification = CustomerContent;
            TableRelation = Student;
            Editable = false;
        }
        field(50131; "Academic Year Code"; Code[10])
        {
            Caption = 'Academic Year';
            DataClassification = CustomerContent;
            TableRelation = "Academic Year";
            Editable = false;
        }
        field(50132; "Programme Code"; Code[20])
        {
            Caption = 'Programme Code';
            DataClassification = CustomerContent;
            TableRelation = Programme;
            Editable = false;
        }
    }
}