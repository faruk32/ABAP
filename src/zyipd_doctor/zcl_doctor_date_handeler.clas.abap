CLASS zcl_doctor_date_handeler DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.
    INTERFACES if_oo_adt_classrun.
  PROTECTED SECTION.
  PRIVATE SECTION.
ENDCLASS.



CLASS ZCL_DOCTOR_DATE_HANDELER IMPLEMENTATION.


  METHOD if_oo_adt_classrun~main.

    SELECT * FROM zipd_doctor WHERE patient_id IS INITIAL OR adm_id IS INITIAL OR vdate IS INITIAL
    INTO TABLE @DATA(it_doc).
    DELETE zipd_doctor FROM TABLE @it_doc.

    SELECT * FROM zipd_doctordt "WHERE patient_id IS INITIAL OR adm_id IS INITIAL OR vdate IS INITIAL
    INTO TABLE @DATA(it_doc_dt).
    DELETE zipd_doctordt FROM TABLE @it_doc_dt.

    SELECT * FROM zipd_doc_item WHERE patient_id IS INITIAL OR adm_id IS INITIAL OR vdate IS INITIAL INTO TABLE @DATA(it_item).
    DELETE zipd_doc_item FROM TABLE @it_item.

    SELECT * FROM zipd_doc_itemdt "WHERE patient_id IS INITIAL OR adm_id IS INITIAL OR vdate IS INITIAL
    INTO TABLE @DATA(it_itemdt).
    DELETE zipd_doc_itemdt FROM TABLE @it_itemdt.

    COMMIT WORK.

  ENDMETHOD.
ENDCLASS.
