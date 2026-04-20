CLASS zclass_delete_data DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.
   INTERFACES if_oo_adt_classrun.
  PROTECTED SECTION.
  PRIVATE SECTION.
ENDCLASS.



CLASS ZCLASS_DELETE_DATA IMPLEMENTATION.


  METHOD if_oo_adt_classrun~main.
*    DELETE FROM zinit_assess_v2.
*    DELETE FROM zinit_ass_dt_v2.
*
*
*    out->write( 'Records deleted' ).
  ENDMETHOD.
ENDCLASS.
