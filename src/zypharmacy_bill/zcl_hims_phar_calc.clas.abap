CLASS zcl_hims_phar_calc DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.
    INTERFACES if_sadl_exit_calc_element_read .
  PROTECTED SECTION.
  PRIVATE SECTION.
ENDCLASS.



CLASS ZCL_HIMS_PHAR_CALC IMPLEMENTATION.


  METHOD if_sadl_exit_calc_element_read~calculate.
    " Adjust to your actual Projection View name
    DATA lt_data TYPE STANDARD TABLE OF ZHIMS_C_PHAR_BILL WITH DEFAULT KEY.
    lt_data = CORRESPONDING #( it_original_data ).

    LOOP AT lt_data ASSIGNING FIELD-SYMBOL(<fs_row>).

      " -------------------------------------------------------
      " Logic for HideIPD:
      " Visible ONLY if status is 'IPD PATIEN'
      " -------------------------------------------------------
      IF <fs_row>-stlocation = 'KLIP' or <fs_row>-stlocation = 'SLIP' .
        <fs_row>-HideIPD = abap_false. " Show
      ELSE.
        <fs_row>-HideIPD = abap_true.  " Hide
      ENDIF.

      " -------------------------------------------------------
      " Logic for HideOther:
      " Visible if status is 'OPD PATIEN', 'REG PATIEN', or 'EXT PATIEN'
      " -------------------------------------------------------
      IF <fs_row>-stlocation = 'KLOP'
         OR <fs_row>-stlocation = 'SLOP'.

        <fs_row>-HideOther = abap_false. " Show
      ELSE.
        <fs_row>-HideOther = abap_true.  " Hide
      ENDIF.

    ENDLOOP.

    ct_calculated_data = CORRESPONDING #( lt_data ).
  ENDMETHOD.


  METHOD if_sadl_exit_calc_element_read~get_calculation_info.
    IF iv_entity = 'ZHIMS_C_PHAR_BILL'.
      LOOP AT it_requested_calc_elements ASSIGNING FIELD-SYMBOL(<fs_calc>).
        " We need ZcustStatus to calculate the visibility flags
        IF <fs_calc> = 'HIDEIPD' OR <fs_calc> = 'HIDEOTHER'.
          INSERT `STLOCATION` INTO TABLE et_requested_orig_elements.
        ENDIF.
      ENDLOOP.
    ENDIF.
  ENDMETHOD.
ENDCLASS.
