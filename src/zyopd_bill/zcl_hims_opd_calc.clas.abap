CLASS zcl_hims_opd_calc DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.
    INTERFACES if_sadl_exit_calc_element_read .
  PROTECTED SECTION.
  PRIVATE SECTION.
ENDCLASS.



CLASS ZCL_HIMS_OPD_CALC IMPLEMENTATION.


  METHOD if_sadl_exit_calc_element_read~calculate.
    " Adjust ZC_HIMS_OPD_BILL to your actual Projection View name
    DATA lt_data TYPE STANDARD TABLE OF ZHIMS_C_OPD_BILL WITH DEFAULT KEY.
    lt_data = CORRESPONDING #( it_original_data ).

    LOOP AT lt_data ASSIGNING FIELD-SYMBOL(<fs_row>).

      " Logic 1: If either = 'CL BOOKING' -> Hide _child (Clinic Book)
      IF <fs_row>-either = 'CL BOOKING'.
        <fs_row>-HideService = abap_true.
      ELSE.
        <fs_row>-HideService = abap_false.
      ENDIF.

      " Logic 2: If either = 'OPD SERVIC' -> Hide _child1 (Services)
      IF <fs_row>-either = 'OPD SERVIC'.
        <fs_row>-HideClinic = abap_true.
      ELSE.
        <fs_row>-HideClinic = abap_false.
      ENDIF.

    ENDLOOP.

    ct_calculated_data = CORRESPONDING #( lt_data ).
  ENDMETHOD.


  METHOD if_sadl_exit_calc_element_read~get_calculation_info.
    IF iv_entity = 'ZHIMS_C_OPD_BILL'.
      LOOP AT it_requested_calc_elements ASSIGNING FIELD-SYMBOL(<fs_calc>).
        " We need the 'either' field to calculate both flags
        IF <fs_calc> = 'HIDECLINIC' OR <fs_calc> = 'HIDESERVICE'.
          INSERT `EITHER` INTO TABLE et_requested_orig_elements.
        ENDIF.
      ENDLOOP.
    ENDIF.
  ENDMETHOD.
ENDCLASS.
