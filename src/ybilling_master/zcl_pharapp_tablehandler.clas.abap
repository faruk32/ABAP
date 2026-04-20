CLASS zcl_pharapp_tablehandler DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.

    INTERFACES if_oo_adt_classrun .
  PROTECTED SECTION.
  PRIVATE SECTION.
ENDCLASS.



CLASS ZCL_PHARAPP_TABLEHANDLER IMPLEMENTATION.


  METHOD if_oo_adt_classrun~main.
    SELECT * FROM zbm_pharapp INTO TABLE @DATA(lt_zbm_pharapp).
    DELETE zbm_pharapp FROM TABLE @lt_zbm_pharapp.
  ENDMETHOD.
ENDCLASS.
