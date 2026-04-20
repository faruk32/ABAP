CLASS zcl_extract_std_info DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.
    INTERFACES if_oo_adt_classrun.
  PROTECTED SECTION.
  PRIVATE SECTION.
ENDCLASS.



CLASS ZCL_EXTRACT_STD_INFO IMPLEMENTATION.


  METHOD if_oo_adt_classrun~main.
    DATA(test3) = xco_cp_abap_repository=>object->dtel->for( 'ZLOC_DETL' )->content( )->get_heading_field_label(  ).

    out->write( test3-text ).
  ENDMETHOD.
ENDCLASS.
