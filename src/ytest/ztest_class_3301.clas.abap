CLASS ztest_class_3301 DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.

    INTERFACES if_oo_adt_classrun .
  PROTECTED SECTION.
  PRIVATE SECTION.
ENDCLASS.



CLASS ZTEST_CLASS_3301 IMPLEMENTATION.


  METHOD if_oo_adt_classrun~main.


   TRY.
        DATA(lv_user) = cl_abap_context_info=>get_user_alias( ).
        DATA(lv_user_bp) = cl_abap_context_info=>get_user_business_partner_id( ).
        DATA(lv_user_desc) = cl_abap_context_info=>get_user_description( ).
        DATA(lv_user_format) = cl_abap_context_info=>get_user_formatted_name( ).
        DATA(lv_user_tech) = cl_abap_context_info=>get_user_technical_name( ).

        out->write( lv_user ) .
        out->write( lv_user_bp ) .
        out->write( lv_user_desc ) .
        out->write( lv_user_format ) .
        out->write( lv_user_tech ) .
      CATCH cx_abap_context_info_error.
        "handle exception
    ENDTRY.
  ENDMETHOD.
ENDCLASS.
