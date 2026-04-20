CLASS zcl_auth_app_calc DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.
    INTERFACES if_sadl_exit_calc_element_read .
  PROTECTED SECTION.
  PRIVATE SECTION.
ENDCLASS.



CLASS ZCL_AUTH_APP_CALC IMPLEMENTATION.


  METHOD if_sadl_exit_calc_element_read~calculate.
    " Data types for the projection view (adjust name ZC_AUTH_APP to your actual projection view name)
    DATA lt_original_data TYPE STANDARD TABLE OF ZC_AUTH_APP WITH DEFAULT KEY.

    lt_original_data = CORRESPONDING #( it_original_data ).

    LOOP AT lt_original_data ASSIGNING FIELD-SYMBOL(<fs_row>).

      " Logic: Show Cancelflag ONLY if Appname is OPDBILL, OPDBILL_S, or OPDBILL_C
      " Therefore: Hide = TRUE if it does NOT match, Hide = FALSE if it matches.

      IF <fs_row>-Appname = 'OPDBILL'
         OR <fs_row>-Appname = 'OPDBILL_SE'
         OR <fs_row>-Appname = 'OPDBILL_CL'
         or <fs_row>-Appname = 'PHARMABILL'.

        " It matches, so it should be visible (Hidden = False)
        <fs_row>-HideCancelFlag = abap_false.

      ELSE.
        " It does not match, so it should be hidden (Hidden = True)
        <fs_row>-HideCancelFlag = abap_true.
      ENDIF.

    ENDLOOP.

    ct_calculated_data = CORRESPONDING #( lt_original_data ).
  ENDMETHOD.


  METHOD if_sadl_exit_calc_element_read~get_calculation_info.
    " Tell the framework we need the 'Appname' field to calculate 'HideCancelFlag'
    IF iv_entity = 'ZC_AUTH_APP'. " <--- Ensure this matches your Projection View Name
      LOOP AT it_requested_calc_elements ASSIGNING FIELD-SYMBOL(<fs_calc_element>).
        IF <fs_calc_element> = 'HIDECANCELFLAG'.
          " Use backticks for STRING type to match ET_REQUESTED_ORIG_ELEMENTS line type
          INSERT `APPNAME` INTO TABLE et_requested_orig_elements.
        ENDIF.
      ENDLOOP.
    ENDIF.
  ENDMETHOD.
ENDCLASS.
