CLASS zcl_posting_manual_entry_log DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .


  PUBLIC SECTION.

    CLASS-METHODS: set_data_manual_entry
    IMPORTING lt_bed TYPE ANY TABLE
              lt_spr TYPE ANY TABLE
              lt_doc TYPE ANY TABLE
              lt_pharma TYPE ANY TABLE
              lt_ot TYPE ANY TABLE.
    interfaces if_oo_adt_classrun .
  PROTECTED SECTION.
  PRIVATE SECTION.
ENDCLASS.



CLASS ZCL_POSTING_MANUAL_ENTRY_LOG IMPLEMENTATION.


  METHOD if_oo_adt_classrun~main.
  ENDMETHOD.


  METHOD set_data_manual_entry.

  ENDMETHOD.
ENDCLASS.
