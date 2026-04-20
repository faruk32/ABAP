CLASS zcl_phar_indent_drft_handeler DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .


  PUBLIC SECTION.
    INTERFACES if_oo_adt_classrun .
  PROTECTED SECTION.
  PRIVATE SECTION.
ENDCLASS.



CLASS ZCL_PHAR_INDENT_DRFT_HANDELER IMPLEMENTATION.


  METHOD if_oo_adt_classrun~main.

    SELECT * FROM zphar_indent_dt INTO TABLE @DATA(lt_indent_drft).
    DELETE zphar_indent_dt FROM TABLE @lt_indent_drft.

  ENDMETHOD.
ENDCLASS.
