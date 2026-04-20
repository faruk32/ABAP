CLASS zcl_calc_newuhid_hidden DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.
    INTERFACES if_sadl_exit_calc_element_read .
  PROTECTED SECTION.
  PRIVATE SECTION.
ENDCLASS.



CLASS ZCL_CALC_NEWUHID_HIDDEN IMPLEMENTATION.


  METHOD if_sadl_exit_calc_element_read~calculate.
    DATA lt_calculated_data TYPE STANDARD TABLE OF zhims_c_patient_reg WITH DEFAULT KEY.
    DATA(lv_current_user) = cl_abap_context_info=>get_user_technical_name( ).
    " Move original data into our local table
    lt_calculated_data = CORRESPONDING #( it_original_data ).

    " Loop through the records and calculate the visibility based on the logged-in user
    LOOP AT lt_calculated_data ASSIGNING FIELD-SYMBOL(<ls_data>).
      IF lv_current_user = 'CB9980000000'.
        <ls_data>-is_newuhid_hidden = abap_false. " False means DO NOT hide
      ELSE.
        <ls_data>-is_newuhid_hidden = abap_true.  " True means HIDE
      ENDIF.
    ENDLOOP.

    " Return the updated data back to the framework
    ct_calculated_data = CORRESPONDING #( lt_calculated_data ).
  ENDMETHOD.


  METHOD if_sadl_exit_calc_element_read~get_calculation_info.
    " No additional database fields are required to calculate this,
    " as we only rely on the system variable sy-uname.
  ENDMETHOD.
ENDCLASS.
