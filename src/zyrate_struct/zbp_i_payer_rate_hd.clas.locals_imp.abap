CLASS lcl_shared_context DEFINITION CREATE PRIVATE.
  PUBLIC SECTION.
    CLASS-DATA gv_action_triggered TYPE abap_bool VALUE abap_false.
ENDCLASS.

CLASS lcl_shared_context IMPLEMENTATION.
ENDCLASS.

CLASS lhc_zi_payer_doc_item DEFINITION INHERITING FROM cl_abap_behavior_handler.

  PRIVATE SECTION.

    METHODS check_doctor_dtrange FOR VALIDATE ON SAVE
      IMPORTING keys FOR zi_payer_doc_item~check_doctor_dtrange.
    METHODS mandatory_field_doctor FOR VALIDATE ON SAVE
      IMPORTING keys FOR zi_payer_doc_item~mandatory_field_doctor.
    METHODS doctor_charge FOR DETERMINE ON MODIFY
      IMPORTING keys FOR zi_payer_doc_item~doctor_charge.

ENDCLASS.

CLASS lhc_zi_payer_doc_item IMPLEMENTATION.

  METHOD check_doctor_dtrange.

    READ ENTITIES OF zi_payer_rate_hd IN LOCAL MODE
    ENTITY zi_payer_doc_item  ALL FIELDS
    WITH CORRESPONDING #( keys )
    RESULT DATA(lt_doctor).

    DATA : report_error LIKE LINE OF reported-zi_payer_doc_item,
           failed_error LIKE LINE OF failed-zi_payer_doc_item.

    LOOP AT lt_doctor INTO DATA(ls_doctor).

      SELECT * FROM zdoc_payer_rate
      WHERE payer = @ls_doctor-payer
      AND uhid = @ls_doctor-uhid
      AND docid = @ls_doctor-Docid
      AND slno <> @ls_doctor-Slno
      AND location = @ls_doctor-location
      INTO TABLE @DATA(lt_doctor_date).

      LOOP AT lt_doctor_date INTO DATA(ls_doctor_date).

        IF ( ls_doctor-validfo BETWEEN ls_doctor_date-validfo AND ls_doctor_date-validto OR
             ls_doctor-validto BETWEEN ls_doctor_date-validfo AND ls_doctor_date-validto OR
             ls_doctor_date-validfo BETWEEN ls_doctor-validfo AND ls_doctor-validto )
             AND ls_doctor-Docid = ls_doctor_date-docid.

          DATA error_name TYPE sxco_ad_object_name.
          failed_error-%key = ls_doctor-%key.
          report_error-%element-%field-Docid = if_abap_behv=>mk-on.
          error_name =  'DOCID'.
          DATA(error_label) = CONV string( '' ).
          TRY.
              error_label = xco_cp_abap_repository=>object->dtel->for( |DOCID| )->content( )->get_heading_field_label(  )-text.
            CATCH cx_root.
              error_label = error_name.
          ENDTRY.
          report_error-%msg = new_message_with_text(
                                                       severity = if_abap_behv_message=>severity-error
                                                       text       = |{ ls_doctor-Docid } Already exist in date range | ).
          APPEND report_error  TO reported-zi_payer_doc_item.
          CLEAR: report_error.
          APPEND failed_error TO failed-zi_payer_doc_item.
          CLEAR: failed_error.

        ENDIF.
      ENDLOOP.
    ENDLOOP.

  ENDMETHOD.

  METHOD mandatory_field_doctor.

    DATA permission_request TYPE STRUCTURE FOR PERMISSIONS REQUEST zi_payer_doc_item.
    DATA reported_patient LIKE LINE OF reported-zi_payer_doc_item.
    DATA(description_permission_request) = CAST cl_abap_structdescr( cl_abap_typedescr=>describe_by_data_ref( REF #( permission_request-%field ) ) ).
    DATA(components_permission_request) = description_permission_request->get_components(  ).

    LOOP AT components_permission_request INTO DATA(component_permission_request).
      permission_request-%field-(component_permission_request-name) = if_abap_behv=>mk-on.
    ENDLOOP.

    " Get current field values
    READ ENTITIES OF zi_payer_rate_hd IN LOCAL MODE
    ENTITY zi_payer_doc_item
    ALL FIELDS
    WITH CORRESPONDING #( keys )
    RESULT DATA(entities).

    LOOP AT entities INTO DATA(entity).

      GET PERMISSIONS ONLY INSTANCE FEATURES ENTITY zi_payer_doc_item
                FROM VALUE #( ( %key = entity-%key  ) )
                REQUEST permission_request
                RESULT DATA(permission_result)
                FAILED DATA(failed_permission_result)
                REPORTED DATA(reported_permission_result).

      LOOP AT components_permission_request INTO component_permission_request.

        "permission result for instances (field ( features : instance ) MandFieldInstfeat;) is stored in an internal table.
        "So we have to retrieve the information for the current entity
        "whereas the global information (field ( mandatory ) MandFieldBdef;) is stored in a structure

        IF ( permission_result-instances[ KEY entity %key = entity-%key  ]-%field-(component_permission_request-name) = if_abap_behv=>fc-f-mandatory OR
             permission_result-global-%field-(component_permission_request-name) = if_abap_behv=>fc-f-mandatory ) AND
             entity-(component_permission_request-name) IS INITIAL.

          APPEND VALUE #( %tky = entity-%tky ) TO failed-zi_payer_doc_item.

          "since %element-(component_permission_request-name) = if_abap_behv=>mk-on could not be added using a VALUE statement
          "add the value via assigning value to the field of a structure

          CLEAR reported_patient.
          reported_patient-%tky = entity-%tky.
          reported_patient-%element-(component_permission_request-name) = if_abap_behv=>mk-on.
          DATA(error_name) = CONV sxco_ad_object_name(  component_permission_request-name ).
          DATA(error_lable) = CONV string( '' ).
          TRY.
              error_lable = xco_cp_abap_repository=>object->dtel->for( |{ component_permission_request-name }| )->content( )->get_heading_field_label(  )-text.
            CATCH cx_root.
              error_lable = error_name.
          ENDTRY.
          reported_patient-%msg = new_message_with_text(
                                                           severity = if_abap_behv_message=>severity-error
                                                           text       = |Mandatory field { error_lable } is Empty| ).
*        REPORTED_PHAR_BILL_LI-%MSG = conv c( 'test |{ component_permission_request-name }|').

          APPEND reported_patient  TO reported-zi_payer_doc_item.

        ENDIF.
      ENDLOOP.

    ENDLOOP.

  ENDMETHOD.

  METHOD doctor_charge.

    DATA: lv_gen  TYPE zi_payer_doc_item-Exerate,
          lv_icu  TYPE zi_payer_doc_item-Exerate,
          lv_exe  TYPE zi_payer_doc_item-Exerate,
          lv_dou  TYPE zi_payer_doc_item-Exerate,
          lv_sin  TYPE zi_payer_doc_item-Exerate,
          lv_Sui  TYPE zi_payer_doc_item-Exerate,
          lv_Iso  TYPE zi_payer_doc_item-Exerate,
          lv_Out  TYPE zi_payer_doc_item-Exerate,
          lv_gei  TYPE zi_payer_doc_item-Exerate,
          lv_pvt  TYPE zi_payer_doc_item-Exerate,
          lv_nurs TYPE zi_payer_doc_item-Exerate,
          lv_paed TYPE zi_payer_doc_item-Exerate,
          lv_picu TYPE zi_payer_doc_item-Exerate,
          lv_nicu TYPE zi_payer_doc_item-Exerate,
          lv_icul TYPE zi_payer_doc_item-Exerate,
          lv_burn TYPE zi_payer_doc_item-Exerate.

    READ ENTITIES OF zi_payer_rate_hd IN LOCAL MODE
    ENTITY zi_payer_doc_item  ALL FIELDS
    WITH CORRESPONDING #( keys )
    RESULT DATA(lt_doctor).

    IF lcl_shared_context=>gv_action_triggered = abap_false.
      LOOP AT lt_doctor INTO DATA(ls_doctor).
        IF ls_doctor-Docid IS NOT INITIAL.
          IF ls_doctor-Payer = 'ZPPN'.
            lv_gen = 1800.
            lv_icu = 2000.
            lv_exe = 2000.
            lv_dou = 1800.
            lv_sin = 1800.
            lv_Sui = 2000.
            lv_Iso = 2500.
            lv_Out = 1.
            lv_gei = 2000.
            lv_pvt = 2000.
            lv_nurs = 1500.
            lv_paed = 1500.
            lv_picu = 2500.
            lv_nicu = 2000.
            lv_icul = 2000.
            lv_burn = 2500.

          ELSEIF ls_doctor-Payer = 'ZTPA'.
            lv_gen = 900.
            lv_icu = 1500.
            lv_exe = 1110.
            lv_dou = 1250.
            lv_sin = 1600.
            lv_Sui = 2100.
            lv_Iso = 1500.
            lv_Out = 1.
            lv_gei = 1500.
            lv_pvt = 1500.
            lv_nurs = 1500.
            lv_paed = 1500.
            lv_picu = 2500.
            lv_nicu = 2000.
            lv_icul = 1110.
            lv_burn = 1500.

          ELSEIF ls_doctor-Payer = 'ZIND'.
            lv_gen = 1500.
            lv_icu = 2000.
            lv_exe = 1500.
            lv_dou = 1500.
            lv_sin = 1500.
            lv_Sui = 3000.
            lv_Iso = 2000.
            lv_Out = 800.
            lv_gei = 1400.
            lv_pvt = 1800.
            lv_nurs = 1500.
            lv_paed = 1500.
            lv_picu = 2500.
            lv_nicu = 2000.
            lv_icul = 1500.
            lv_burn = 2000.

          ELSEIF ls_doctor-Payer = 'ZCGH'.
            lv_gen = 350.
            lv_icu = 350.
            lv_exe = 350.
            lv_dou = 350.
            lv_sin = 350.
            lv_Sui = 350.
            lv_Iso = 350.
            lv_Out = 350.
            lv_gei = 350.
            lv_pvt = 350.
            lv_nurs = 350.
            lv_paed = 350.
            lv_picu = 350.
            lv_nicu = 350.
            lv_icul = 350.
            lv_burn = 350.

          ELSEIF ls_doctor-Payer = 'ZWBH'.
            lv_gen = 250.
            lv_icu = 250.
            lv_exe = 250.
            lv_dou = 250.
            lv_sin = 250.
            lv_Sui = 250.
            lv_Iso = 250.
            lv_Out = 250.
            lv_gei = 250.
            lv_pvt = 250.
            lv_nurs = 250.
            lv_paed = 250.
            lv_picu = 250.
            lv_nicu = 250.
            lv_icul = 250.
            lv_burn = 250.
          ENDIF.
        ENDIF.

        MODIFY ENTITIES OF zi_payer_rate_hd IN LOCAL MODE
            ENTITY zi_payer_doc_item
            UPDATE FIELDS ( rate Icurate Exerate Dourate Sinrate Suirate Isorate Outrate geisorate
                            pvtisorate nursrate  paedwrdrate picurate nicurate iculrate burnrate )
            WITH VALUE #( (
                            %key = ls_doctor-%key
                            %is_draft = ls_doctor-%is_draft
                            Rate        = lv_gen
                            Icurate     = lv_icu
                            Exerate     = lv_exe
                            Dourate     = lv_dou
                            Sinrate     = lv_sin
                            Suirate     = lv_Sui
                            Isorate     = lv_Iso
                            Outrate     = lv_Out
                            geisorate   = lv_gei
                            pvtisorate  = lv_pvt
                            nursrate    = lv_nurs
                            paedwrdrate = lv_paed
                            picurate    = lv_picu
                            nicurate    = lv_nicu
                            iculrate    = lv_icul
                            burnrate    = lv_burn

                            %control = VALUE #(
                            Rate        = if_abap_behv=>mk-on
                            Icurate     = if_abap_behv=>mk-on
                            Exerate     = if_abap_behv=>mk-on
                            Dourate     = if_abap_behv=>mk-on
                            Sinrate     = if_abap_behv=>mk-on
                            Suirate     = if_abap_behv=>mk-on
                            Isorate     = if_abap_behv=>mk-on
                            Outrate     = if_abap_behv=>mk-on
                            geisorate   = if_abap_behv=>mk-on
                            pvtisorate  = if_abap_behv=>mk-on
                            nursrate    = if_abap_behv=>mk-on
                            paedwrdrate = if_abap_behv=>mk-on
                            picurate    = if_abap_behv=>mk-on
                            nicurate    = if_abap_behv=>mk-on
                            iculrate    = if_abap_behv=>mk-on
                            burnrate    = if_abap_behv=>mk-on

                              ) ) ).

      ENDLOOP.
    ENDIF.

  ENDMETHOD.

ENDCLASS.

CLASS lhc_zi_payer_bed_item DEFINITION INHERITING FROM cl_abap_behavior_handler.

  PRIVATE SECTION.

    METHODS check_bed_dtrange FOR VALIDATE ON SAVE
      IMPORTING keys FOR zi_payer_bed_item~check_bed_dtrange.
    METHODS mandatory_field_bed FOR VALIDATE ON SAVE
      IMPORTING keys FOR zi_payer_bed_item~mandatory_field_bed.

ENDCLASS.

CLASS lhc_zi_payer_bed_item IMPLEMENTATION.

  METHOD check_bed_dtrange.

    READ ENTITIES OF zi_payer_rate_hd IN LOCAL MODE
    ENTITY zi_payer_bed_item  ALL FIELDS
    WITH CORRESPONDING #( keys )
    RESULT DATA(lt_bed).

    DATA : report_error LIKE LINE OF reported-zi_payer_bed_item,
           failed_error LIKE LINE OF failed-zi_payer_bed_item.

    LOOP AT lt_bed INTO DATA(ls_bed).

      SELECT * FROM zbed_master
      WHERE payer = @ls_bed-payer
      AND uhid = @ls_bed-uhid
      AND bedid = @ls_bed-Bedid
      AND slno <> @ls_bed-Slno
      AND location = @ls_bed-location
      INTO TABLE @DATA(lt_bed_date).

      LOOP AT lt_bed_date INTO DATA(ls_bed_date).

        IF ( ls_bed-validfo BETWEEN ls_bed_date-validfo AND ls_bed_date-validto OR
             ls_bed-validto BETWEEN ls_bed_date-validfo AND ls_bed_date-validto OR
             ls_bed_date-validfo BETWEEN ls_bed-validfo AND ls_bed-validto )
             AND ls_bed-Bedid = ls_bed_date-bedid.

          DATA error_name TYPE sxco_ad_object_name.
          failed_error-%key = ls_bed-%key.
          report_error-%element-%field-Bedid = if_abap_behv=>mk-on.
          error_name =  'BEDID'.
          DATA(error_label) = CONV string( '' ).
          TRY.
              error_label = xco_cp_abap_repository=>object->dtel->for( |BEDID| )->content( )->get_heading_field_label(  )-text.
            CATCH cx_root.
              error_label = error_name.
          ENDTRY.
          report_error-%msg = new_message_with_text(
                                                       severity = if_abap_behv_message=>severity-error
                                                       text       = |{ ls_bed-Bedid } Already exist in date range | ).
          APPEND report_error  TO reported-zi_payer_bed_item.
          CLEAR: report_error.
          APPEND failed_error TO failed-zi_payer_bed_item.
          CLEAR: failed_error.

        ENDIF.
      ENDLOOP.
    ENDLOOP.
  ENDMETHOD.

  METHOD mandatory_field_bed.

    DATA permission_request TYPE STRUCTURE FOR PERMISSIONS REQUEST zi_payer_bed_item.
    DATA reported_patient LIKE LINE OF reported-zi_payer_bed_item.
    DATA(description_permission_request) = CAST cl_abap_structdescr( cl_abap_typedescr=>describe_by_data_ref( REF #( permission_request-%field ) ) ).
    DATA(components_permission_request) = description_permission_request->get_components(  ).

    LOOP AT components_permission_request INTO DATA(component_permission_request).
      permission_request-%field-(component_permission_request-name) = if_abap_behv=>mk-on.
    ENDLOOP.

    " Get current field values
    READ ENTITIES OF zi_payer_rate_hd IN LOCAL MODE
    ENTITY zi_payer_bed_item
    ALL FIELDS
    WITH CORRESPONDING #( keys )
    RESULT DATA(entities).

    LOOP AT entities INTO DATA(entity).

      GET PERMISSIONS ONLY INSTANCE FEATURES ENTITY zi_payer_bed_item
                FROM VALUE #( ( %key = entity-%key  ) )
                REQUEST permission_request
                RESULT DATA(permission_result)
                FAILED DATA(failed_permission_result)
                REPORTED DATA(reported_permission_result).

      LOOP AT components_permission_request INTO component_permission_request.

        "permission result for instances (field ( features : instance ) MandFieldInstfeat;) is stored in an internal table.
        "So we have to retrieve the information for the current entity
        "whereas the global information (field ( mandatory ) MandFieldBdef;) is stored in a structure

        IF ( permission_result-instances[ KEY entity %key = entity-%key  ]-%field-(component_permission_request-name) = if_abap_behv=>fc-f-mandatory OR
             permission_result-global-%field-(component_permission_request-name) = if_abap_behv=>fc-f-mandatory ) AND
             entity-(component_permission_request-name) IS INITIAL.

          APPEND VALUE #( %tky = entity-%tky ) TO failed-zi_payer_bed_item.

          "since %element-(component_permission_request-name) = if_abap_behv=>mk-on could not be added using a VALUE statement
          "add the value via assigning value to the field of a structure

          CLEAR reported_patient.
          reported_patient-%tky = entity-%tky.
          reported_patient-%element-(component_permission_request-name) = if_abap_behv=>mk-on.
          DATA(error_name) = CONV sxco_ad_object_name(  component_permission_request-name ).
          DATA(error_lable) = CONV string( '' ).
          TRY.
              error_lable = xco_cp_abap_repository=>object->dtel->for( |{ component_permission_request-name }| )->content( )->get_heading_field_label(  )-text.
            CATCH cx_root.
              error_lable = error_name.
          ENDTRY.
          reported_patient-%msg = new_message_with_text(
                                                           severity = if_abap_behv_message=>severity-error
                                                           text       = |Mandatory field { error_lable } is Empty| ).
*        REPORTED_PHAR_BILL_LI-%MSG = conv c( 'test |{ component_permission_request-name }|').

          APPEND reported_patient  TO reported-zi_payer_bed_item.

        ENDIF.
      ENDLOOP.

    ENDLOOP.

  ENDMETHOD.

ENDCLASS.

CLASS lhc_zi_payer_rate_item DEFINITION INHERITING FROM cl_abap_behavior_handler.

  PRIVATE SECTION.

    METHODS check_material_dtrange FOR VALIDATE ON SAVE
      IMPORTING keys FOR zi_payer_rate_item~check_material_dtrange.
    METHODS mandatory_field_service FOR VALIDATE ON SAVE
      IMPORTING keys FOR zi_payer_rate_item~mandatory_field_service.
    METHODS service_charge FOR DETERMINE ON MODIFY
      IMPORTING keys FOR zi_payer_rate_item~service_charge.

ENDCLASS.

CLASS lhc_zi_payer_rate_item IMPLEMENTATION.

  METHOD check_material_dtrange.

    READ ENTITIES OF zi_payer_rate_hd IN LOCAL MODE
    ENTITY zi_payer_rate_item  ALL FIELDS
    WITH CORRESPONDING #( keys )
    RESULT DATA(lt_service).

    DATA : report_error LIKE LINE OF reported-zi_payer_rate_item,
           failed_error LIKE LINE OF failed-zi_payer_rate_item.

    LOOP AT lt_service INTO DATA(ls_service).

      SELECT * FROM zpayer_rate_itm
      WHERE payer = @ls_service-payer
      AND uhid = @ls_service-uhid
      AND matnr = @ls_service-matnr
      AND slno <> @ls_service-slno
      AND location = @ls_service-location
      INTO TABLE @DATA(lt_service_date).

      LOOP AT lt_service_date INTO DATA(ls_service_date).


        IF ( ls_service-validfo BETWEEN ls_service_date-validfo AND ls_service_date-validto OR
             ls_service-validto BETWEEN ls_service_date-validfo AND ls_service_date-validto OR
             ls_service_date-validfo BETWEEN ls_service-validfo AND ls_service-validto )
             AND ls_service-matnr = ls_service_date-matnr.

          DATA error_name TYPE sxco_ad_object_name.
          failed_error-%key = ls_service-%key.
          report_error-%element-%field-matnr = if_abap_behv=>mk-on.
          error_name =  'MATNR'.
          DATA(error_label) = CONV string( '' ).
          TRY.
              error_label = xco_cp_abap_repository=>object->dtel->for( |MATNR| )->content( )->get_heading_field_label(  )-text.
            CATCH cx_root.
              error_label = error_name.
          ENDTRY.
          report_error-%msg = new_message_with_text(
                                                       severity = if_abap_behv_message=>severity-error
                                                       text       = |{ ls_service-matnr } Already exist in date range | ).
          APPEND report_error  TO reported-zi_payer_rate_item.
          CLEAR: report_error.
          APPEND failed_error TO failed-zi_payer_rate_item.
          CLEAR: failed_error.

        ENDIF.
      ENDLOOP.
    ENDLOOP.

  ENDMETHOD.

  METHOD mandatory_field_service.

    DATA permission_request TYPE STRUCTURE FOR PERMISSIONS REQUEST zi_payer_rate_item.
    DATA reported_patient LIKE LINE OF reported-zi_payer_rate_item.
    DATA(description_permission_request) = CAST cl_abap_structdescr( cl_abap_typedescr=>describe_by_data_ref( REF #( permission_request-%field ) ) ).
    DATA(components_permission_request) = description_permission_request->get_components(  ).

    LOOP AT components_permission_request INTO DATA(component_permission_request).
      permission_request-%field-(component_permission_request-name) = if_abap_behv=>mk-on.
    ENDLOOP.

    " Get current field values
    READ ENTITIES OF zi_payer_rate_hd IN LOCAL MODE
    ENTITY zi_payer_rate_item
    ALL FIELDS
    WITH CORRESPONDING #( keys )
    RESULT DATA(entities).

    LOOP AT entities INTO DATA(entity).

      GET PERMISSIONS ONLY INSTANCE FEATURES ENTITY zi_payer_rate_item
                FROM VALUE #( ( %key = entity-%key  ) )
                REQUEST permission_request
                RESULT DATA(permission_result)
                FAILED DATA(failed_permission_result)
                REPORTED DATA(reported_permission_result).

      LOOP AT components_permission_request INTO component_permission_request.

        "permission result for instances (field ( features : instance ) MandFieldInstfeat;) is stored in an internal table.
        "So we have to retrieve the information for the current entity
        "whereas the global information (field ( mandatory ) MandFieldBdef;) is stored in a structure

        IF ( permission_result-instances[ KEY entity %key = entity-%key  ]-%field-(component_permission_request-name) = if_abap_behv=>fc-f-mandatory OR
             permission_result-global-%field-(component_permission_request-name) = if_abap_behv=>fc-f-mandatory ) AND
             entity-(component_permission_request-name) IS INITIAL.

          APPEND VALUE #( %tky = entity-%tky ) TO failed-zi_payer_rate_item.

          "since %element-(component_permission_request-name) = if_abap_behv=>mk-on could not be added using a VALUE statement
          "add the value via assigning value to the field of a structure

          CLEAR reported_patient.
          reported_patient-%tky = entity-%tky.
          reported_patient-%element-(component_permission_request-name) = if_abap_behv=>mk-on.
          DATA(error_name) = CONV sxco_ad_object_name(  component_permission_request-name ).
          DATA(error_lable) = CONV string( '' ).
          TRY.
              error_lable = xco_cp_abap_repository=>object->dtel->for( |{ component_permission_request-name }| )->content( )->get_heading_field_label(  )-text.
            CATCH cx_root.
              error_lable = error_name.
          ENDTRY.
          reported_patient-%msg = new_message_with_text(
                                                           severity = if_abap_behv_message=>severity-error
                                                           text       = |Mandatory field { error_lable } is Empty| ).
*        REPORTED_PHAR_BILL_LI-%MSG = conv c( 'test |{ component_permission_request-name }|').

          APPEND reported_patient  TO reported-zi_payer_rate_item.

        ENDIF.
      ENDLOOP.

    ENDLOOP.

  ENDMETHOD.

  METHOD service_charge.

    DATA: lv_charge TYPE zi_payer_rate_item-rate1.

    READ ENTITIES OF zi_payer_rate_hd IN LOCAL MODE
    ENTITY zi_payer_rate_item  ALL FIELDS
    WITH CORRESPONDING #( keys )
    RESULT DATA(lt_service).

    IF lcl_shared_context=>gv_action_triggered = abap_false.
      LOOP AT lt_service INTO DATA(ls_service).
        IF ls_service-matnr IS NOT INITIAL.
          lv_charge = 1.
        ENDIF.
        MODIFY ENTITIES OF zi_payer_rate_hd IN LOCAL MODE
          ENTITY zi_payer_rate_item
          UPDATE FIELDS ( rate rate1 rate2 rate3 rate4 rate5 rate6 rate7 rate8 geisorate
                          pvtisorate nursrate  paedwrdrate picurate nicurate iculrate burnrate )
          WITH VALUE #( (
                          %key = ls_service-%key
                          %is_draft = ls_service-%is_draft
                          rate        = lv_charge
                          rate1       = lv_charge
                          rate2       = lv_charge
                          rate3       = lv_charge
                          rate4       = lv_charge
                          rate5       = lv_charge
                          rate6       = lv_charge
                          rate7       = lv_charge
                          rate8       = lv_charge
                          geisorate   = lv_charge
                          pvtisorate  = lv_charge
                          nursrate    = lv_charge
                          paedwrdrate = lv_charge
                          picurate    = lv_charge
                          nicurate    = lv_charge
                          iculrate    = lv_charge
                          burnrate    = lv_charge
                          %control = VALUE #(
                          rate        = if_abap_behv=>mk-on
                          rate1       = if_abap_behv=>mk-on
                          rate2       = if_abap_behv=>mk-on
                          rate3       = if_abap_behv=>mk-on
                          rate4       = if_abap_behv=>mk-on
                          rate5       = if_abap_behv=>mk-on
                          rate6       = if_abap_behv=>mk-on
                          rate7       = if_abap_behv=>mk-on
                          rate8       = if_abap_behv=>mk-on
                          geisorate   = if_abap_behv=>mk-on
                          pvtisorate  = if_abap_behv=>mk-on
                          nursrate    = if_abap_behv=>mk-on
                          paedwrdrate = if_abap_behv=>mk-on
                          picurate    = if_abap_behv=>mk-on
                          nicurate    = if_abap_behv=>mk-on
                          iculrate    = if_abap_behv=>mk-on
                          burnrate    = if_abap_behv=>mk-on
                            ) ) ).

      ENDLOOP.
    ENDIF.
  ENDMETHOD.

ENDCLASS.

CLASS lsc_zi_payer_rate_hd DEFINITION INHERITING FROM cl_abap_behavior_saver.

  PROTECTED SECTION.

    METHODS save_modified REDEFINITION.

ENDCLASS.

CLASS lsc_zi_payer_rate_hd IMPLEMENTATION.

  METHOD save_modified.

*    DATA: lt_bed_create     TYPE STANDARD TABLE OF zbed_master,
*          lt_bed_create2     TYPE STANDARD TABLE OF zbed_master,
*          lt_service_create TYPE STANDARD TABLE OF zpayer_rate_itm,
*          lt_service_create2 TYPE STANDARD TABLE OF zpayer_rate_itm,
*          lt_doctor_create  TYPE STANDARD TABLE OF zdoc_payer_rate,
*          lt_doctor_create2  TYPE STANDARD TABLE OF zdoc_payer_rate,
*          wa_bed_create     TYPE zbed_master,
*          wa_service_create TYPE zpayer_rate_itm,
*          wa_doctor_create  TYPE zdoc_payer_rate.
*
*    IF create-zi_payer_bed_item IS NOT INITIAL.
*      lt_bed_create = CORRESPONDING #( create-zi_payer_bed_item ).
*    ENDIF.
*
*    IF create-zi_payer_rate_item IS NOT INITIAL.
*      lt_service_create = CORRESPONDING #( create-zi_payer_rate_item ).
*    ENDIF.
*
*    IF create-zi_payer_doc_item IS NOT INITIAL.
*      lt_doctor_create = CORRESPONDING #( create-zi_payer_doc_item ).
*    ENDIF.
****************************Bed Created started by sudipta***********************
*    IF lt_bed_create IS NOT INITIAL.
*
*      SELECT * FROM zbed_master INTO TABLE @DATA(lt_bed).
*
*      SORT lt_bed BY payer uhid DESCENDING.
*
*      DELETE ADJACENT DUPLICATES FROM lt_bed COMPARING payer uhid.
*
*      LOOP AT lt_bed ASSIGNING FIELD-SYMBOL(<fs_bed>).
*        READ TABLE lt_bed_create INTO DATA(wa_bed) INDEX 1.
*        MOVE-CORRESPONDING wa_bed to wa_bed_create.
*        wa_bed_create-payer = <fs_bed>-payer.
*        wa_bed_create-uhid = <fs_bed>-uhid.
*        DATA(lv_slno) = <fs_bed>-slno.
*
*        lv_slno = lv_slno + 1.
*
*        wa_bed_create-slno = lv_slno.
*
*        APPEND wa_bed_create to lt_bed_create2.
*        clear: wa_bed_create,lv_slno.
*
*
*      ENDLOOP.
*      if lt_bed_create2 is NOT INITIAL.
*
*      DELETE lt_bed_create2 WHERE payer = wa_bed-payer AND uhid = wa_bed-uhid.
*
*      INSERT zbed_master FROM TABLE @lt_bed_create2.
*      ENDIF.
*
*    ENDIF.
***********************Bed Create ended by sudipta****************************
*
*    IF lt_service_create IS NOT INITIAL.
*
*      SELECT * FROM zpayer_rate_itm INTO TABLE @DATA(lt_service).
*
*      SORT lt_service BY payer uhid DESCENDING.
*
*      DELETE ADJACENT DUPLICATES FROM lt_service COMPARING payer uhid.
*
*      LOOP AT lt_service ASSIGNING FIELD-SYMBOL(<fs_service>).
*        READ TABLE lt_service_create INTO DATA(wa_service) INDEX 1.
*        MOVE-CORRESPONDING wa_service to wa_service_create.
*        wa_service_create-payer = <fs_service>-payer.
*        wa_service_create-uhid = <fs_service>-uhid.
*        DATA(lv_slno2) = <fs_service>-slno.
*
*        lv_slno2 = lv_slno2 + 1.
*
*        wa_service_create-slno = lv_slno2.
*
*        APPEND wa_service_create to lt_service_create2.
*        clear: wa_service_create,lv_slno2.
*
*
*      ENDLOOP.
*      if lt_service_create2 is NOT INITIAL.
*
*      DELETE lt_service_create2 WHERE payer = wa_service-payer AND uhid = wa_service-uhid and matnr = wa_service-matnr.
*
*      INSERT zpayer_rate_itm FROM TABLE @lt_service_create2.
*      ENDIF.
*
*    ENDIF.
*
*    IF lt_doctor_create IS NOT INITIAL.
*
*      SELECT * FROM zdoc_payer_rate INTO TABLE @DATA(lt_doctor).
*
*      SORT lt_doctor BY payer uhid DESCENDING.
*
*      DELETE ADJACENT DUPLICATES FROM lt_doctor COMPARING payer uhid.
*
*      LOOP AT lt_doctor ASSIGNING FIELD-SYMBOL(<fs_doctor>).
*        READ TABLE lt_doctor_create INTO DATA(wa_doctor) INDEX 1.
*        MOVE-CORRESPONDING wa_doctor to wa_doctor_create.
*        wa_doctor_create-payer = <fs_doctor>-payer.
*        wa_doctor_create-uhid = <fs_doctor>-uhid.
*        DATA(lv_slno3) = <fs_doctor>-slno.
*
*        lv_slno3 = lv_slno3 + 1.
*
*        wa_doctor_create-slno = lv_slno3.
*
*        APPEND wa_doctor_create to lt_doctor_create2.
*        clear: wa_doctor_create,lv_slno3.
*
*
*      ENDLOOP.
*      if lt_doctor_create2 is NOT INITIAL.
*
*      DELETE lt_doctor_create2 WHERE payer = wa_doctor-payer AND uhid = wa_doctor-uhid
*                                 and dept = wa_doctor-dept and docid = wa_doctor-docid.
*
*      INSERT zdoc_payer_rate FROM TABLE @lt_doctor_create2.
*      ENDIF.
*
*    ENDIF.


  ENDMETHOD.

ENDCLASS.

CLASS lhc_zi_payer_rate_hd DEFINITION INHERITING FROM cl_abap_behavior_handler.

  PRIVATE SECTION.


    METHODS downloadtemplate FOR READ
      IMPORTING keys FOR FUNCTION zi_payer_rate_hd~downloadtemplate RESULT result.

    METHODS uploadexcel FOR MODIFY
      IMPORTING keys FOR ACTION zi_payer_rate_hd~uploadexcel.

    METHODS get_global_authorizations FOR GLOBAL AUTHORIZATION
      IMPORTING REQUEST requested_authorizations FOR zi_payer_rate_hd RESULT result.
    METHODS checkdaterange FOR VALIDATE ON SAVE
      IMPORTING keys FOR zi_payer_rate_hd~checkdaterange.

    METHODS convert_date
      IMPORTING iv_date        TYPE zaadhar_no
      RETURNING VALUE(ev_date) TYPE zvdate.




ENDCLASS.

CLASS lhc_zi_payer_rate_hd IMPLEMENTATION.


  METHOD downloadtemplate.
  ENDMETHOD.

  METHOD uploadexcel.
    lcl_shared_context=>gv_action_triggered = abap_true.

    TYPES: BEGIN OF ty_payer_hdr,
             payer TYPE zpayer,
             uhid  TYPE zpatient_id,
             name  TYPE zname,
           END OF ty_payer_hdr,
           BEGIN OF ty_service_rate,
             payer       TYPE zpayer,
             uhid        TYPE zpatient_id,
             matnr       TYPE c LENGTH 18,
             slno        TYPE zslno,
             location    TYPE zlocation,
             matdesc     TYPE zmat_desc,
             matgrp      TYPE zmat_group,
             form        TYPE zsform,
             rate1       TYPE zamount,
             rate2       TYPE zamount,
             rate3       TYPE zamount,
             rate4       TYPE zamount,
             rate5       TYPE zamount,
             rate6       TYPE zamount,
             rate7       TYPE zamount,
             rate8       TYPE zamount,
             geisorate   TYPE zamount,
             pvtisorate  TYPE zamount,
             nursrate    TYPE zamount,
             paedwrdrate TYPE zamount,
             picurate    TYPE zamount,
             nicurate    TYPE zamount,
             iculrate    TYPE zamount,
             burnrate    TYPE zamount,
             gedis       TYPE zdiscount_all,
             icudis      TYPE zdiscount_all,
             exedis      TYPE zdiscount_all,
             doudis      TYPE zdiscount_all,
             sindis      TYPE zdiscount_all,
             suidis      TYPE zdiscount_all,
             isodis      TYPE zdiscount_all,
             outdis      TYPE zdiscount_all,
             geisodis    TYPE zdiscount_all,
             pvtisodis   TYPE zdiscount_all,
             nursdis     TYPE zdiscount_all,
             paedwrddis  TYPE zdiscount_all,
             picudis     TYPE zdiscount_all,
             nicurdis    TYPE zdiscount_all,
             iculdis     TYPE zdiscount_all,
             burndis     TYPE zdiscount_all,
             validfo     TYPE c LENGTH 12,
             validto     TYPE c LENGTH 12,
           END OF ty_service_rate,
           BEGIN OF ty_bed_charges,
             payer    TYPE zpayer,
             uhid     TYPE zpatient_id,
             bedid    TYPE zbed_id,
             slno     TYPE zslno,
             location TYPE zlocation,
             bedtype  TYPE zbed_type,
             ratetype TYPE zchgbl_rate_typ,
             disc     TYPE zdiscount_all,
             rate     TYPE zamount,
             validfo  TYPE c LENGTH 12,
             validto  TYPE c LENGTH 12,
           END OF ty_bed_charges,
           BEGIN OF ty_doctor_fees,
             payer       TYPE zpayer,
             uhid        TYPE zpatient_id,
             dept        TYPE zdept,
             docid       TYPE  zdoc_name,
             slno        TYPE zslno,
             location    TYPE zlocation,
             docname     TYPE zdoc_name,
             deptname    TYPE ztext,
             subdivision TYPE ztext,
             matnr       TYPE matnr,
             matdesc     TYPE zmat_desc,
             matgrp      TYPE zmat_group,
             rate        TYPE zamount,
             icurate     TYPE zamount,
             exerate     TYPE zamount,
             dourate     TYPE zamount,
             sinrate     TYPE zamount,
             suirate     TYPE zamount,
             isorate     TYPE zamount,
             outrate     TYPE zamount,
             geisorate   TYPE zamount,
             pvtisorate  TYPE zamount,
             nursrate    TYPE zamount,
             paedwrdrate TYPE zamount,
             picurate    TYPE zamount,
             nicurate    TYPE zamount,
             iculrate    TYPE zamount,
             burnrate    TYPE zamount,
             gedis       TYPE zdiscount_all,
             icudis      TYPE zdiscount_all,
             exedis      TYPE zdiscount_all,
             doudis      TYPE zdiscount_all,
             sindis      TYPE zdiscount_all,
             suidis      TYPE zdiscount_all,
             isodis      TYPE zdiscount_all,
             outdis      TYPE zdiscount_all,
             geisodis    TYPE zdiscount_all,
             pvtisodis   TYPE zdiscount_all,
             nursdis     TYPE zdiscount_all,
             paedwrddis  TYPE zdiscount_all,
             picudis     TYPE zdiscount_all,
             nicurdis    TYPE zdiscount_all,
             iculdis     TYPE zdiscount_all,
             burndis     TYPE zdiscount_all,
             validfo     TYPE c LENGTH 12,
             validto     TYPE c LENGTH 12,

           END OF ty_doctor_fees,
           BEGIN OF ty_ot_charges,
             payer      TYPE zpayer,
             uhid       TYPE zpatient_id,
             slno       TYPE zslno,
             matnr      TYPE matnr,
             bratetype  TYPE zbedrate_type,
             grade      TYPE zfname,
             otcharge   TYPE zamount,
             surfees    TYPE zamount,
             surassfees TYPE zamount,
             anaesthe   TYPE zamount,
           END OF ty_ot_charges.
    DATA lt_payer_hdr_excel TYPE TABLE FOR CREATE zi_payer_rate_hd.
    DATA lt_service_excel TYPE TABLE FOR CREATE zi_payer_rate_hd\_child.
    DATA lt_bed_excel TYPE TABLE FOR CREATE zi_payer_rate_hd\_bed.
    DATA lt_doctor_excel TYPE TABLE FOR CREATE zi_payer_rate_hd\_doc.
    DATA lt_ot_excel TYPE TABLE FOR CREATE zi_payer_rate_hd\_ot.
    DATA ls_payer_hdr_excel LIKE LINE OF lt_payer_hdr_excel.
    DATA ls_service_excel LIKE LINE OF lt_service_excel.
    DATA ls_bed_excel LIKE LINE OF lt_bed_excel.
    DATA ls_doctor_excel LIKE LINE OF lt_doctor_excel.
    DATA ls_ot_excel LIKE LINE OF lt_ot_excel.
    DATA: lt_payer_hdr TYPE TABLE OF ty_payer_hdr.
    DATA: lt_service_rate TYPE TABLE OF ty_service_rate.
    DATA: lt_bed_charges TYPE TABLE OF ty_bed_charges.
    DATA: lt_doctor_fees TYPE TABLE OF ty_doctor_fees.
    DATA: lt_ot_charges TYPE TABLE OF ty_ot_charges.

    READ TABLE keys ASSIGNING FIELD-SYMBOL(<ls_keys>) INDEX 1.
    IF sy-subrc = 0.
      DATA(lv_filecontent) = <ls_keys>-%param-filecontent.
*      DATA(lv_process) = <ls_keys>-%param-process.
      " LV_FILECONTENT must be populated  with the  complete file content of the .XLSX file
      DATA(lo_read_access) = xco_cp_xlsx=>document->for_file_content( lv_filecontent )->read_access( ).

      " Read Access for the worksheet at position 1 i.e the first  worksheet in the workbook.

*      DATA(lo_worksheet) = lo_read_access->get_workbook( )->worksheet->at_position( 1 ).
      DATA(lo_payer_hdr_ws) = lo_read_access->get_workbook( )->worksheet->for_name( |PAYER HEADER| ).
      DATA(lo_service_rate_ws) = lo_read_access->get_workbook( )->worksheet->for_name( |SERVICE RATE| ).
      DATA(lo_bed_charges_ws) = lo_read_access->get_workbook( )->worksheet->for_name( |BED CHARGES| ).
      DATA(lo_doctor_fees_ws) = lo_read_access->get_workbook( )->worksheet->for_name( |DOCTOR FEES| ).
      DATA(lo_ot_charges_ws) = lo_read_access->get_workbook( )->worksheet->for_name( |OT CHARGES| ).
      DATA(lo_selection_pattern) =  xco_cp_xlsx_selection=>pattern_builder->simple_from_to(
                                    )->from_column( xco_cp_xlsx=>coordinate->for_alphabetic_value( 'A' )
                                    )->to_column( xco_cp_xlsx=>coordinate->for_alphabetic_value( 'AZ' )
                                    )->from_row( xco_cp_xlsx=>coordinate->for_numeric_value( 2 )
                                    )->get_pattern(  ).
      IF lo_payer_hdr_ws IS NOT INITIAL.
        lo_payer_hdr_ws->select( lo_selection_pattern )->row_stream( )->operation->write_to( REF #( lt_payer_hdr ) )->if_xco_xlsx_ra_operation~execute( ).
      ENDIF.
      IF lo_service_rate_ws IS NOT INITIAL.
        lo_service_rate_ws->select( lo_selection_pattern )->row_stream( )->operation->write_to( REF #( lt_service_rate ) )->if_xco_xlsx_ra_operation~execute( ).
      ENDIF.
      IF lo_bed_charges_ws IS NOT INITIAL.
        lo_bed_charges_ws->select( lo_selection_pattern )->row_stream( )->operation->write_to( REF #( lt_bed_charges ) )->if_xco_xlsx_ra_operation~execute( ).
      ENDIF.
      IF lo_doctor_fees_ws IS NOT INITIAL.
        lo_doctor_fees_ws->select( lo_selection_pattern )->row_stream( )->operation->write_to( REF #( lt_doctor_fees ) )->if_xco_xlsx_ra_operation~execute( ).
      ENDIF.
      IF lo_ot_charges_ws IS NOT INITIAL.
        lo_ot_charges_ws->select( lo_selection_pattern )->row_stream( )->operation->write_to( REF #( lt_ot_charges ) )->if_xco_xlsx_ra_operation~execute( ).
      ENDIF.
      IF lt_payer_hdr IS NOT INITIAL.
        LOOP AT lt_payer_hdr ASSIGNING FIELD-SYMBOL(<fs_payer>).
          ls_payer_hdr_excel-%cid = <fs_payer>-payer && <fs_payer>-uhid.
*        ls_payer_hdr_excel-%is_draft = if_abap_behv=>mk-on.
          ls_payer_hdr_excel-payer = <fs_payer>-payer.
          ls_payer_hdr_excel-uhid = <fs_payer>-uhid.
          ls_payer_hdr_excel-name = <fs_payer>-name.
          " For Service
          LOOP AT lt_service_rate INTO DATA(ls_service_rate)
                  WHERE payer = ls_payer_hdr_excel-payer
                  AND uhid = ls_payer_hdr_excel-uhid.

            DATA(fromdate) = convert_date( ls_service_rate-validfo ).
            DATA(todate) = convert_date( ls_service_rate-validto ).
            DATA(sloc) = to_upper( ls_service_rate-location ).
            DATA(lv_matnr) = |{ ls_service_rate-matnr ALPHA = IN }|.
            ls_service_excel = VALUE #(
                                        %cid_ref = ls_payer_hdr_excel-%cid
                                        payer = ls_payer_hdr_excel-payer
                                        uhid = ls_payer_hdr_excel-uhid

*                                      %is_draft = ls_payer_hdr_excel-%is_draft

                                        %target = VALUE #(
                                             (
                                                %cid = ls_payer_hdr_excel-payer && ls_payer_hdr_excel-uhid && ls_service_rate-matnr
                                                && ls_service_rate-slno
*                                              %is_draft  = ls_payer_hdr_excel-%is_draft
                                                %key-payer  = ls_payer_hdr_excel-payer
                                                %key-uhid   = ls_payer_hdr_excel-uhid
                                                %key-matnr  = lv_matnr
                                                %key-slno   = ls_service_rate-slno
                                                location    = sloc
                                                matdesc     = ls_service_rate-matdesc
                                                matgrp      = ls_service_rate-matgrp
                                                form        = ls_service_rate-form
                                                cuky_field  = 'INR'
                                                rate1       = ls_service_rate-rate1
                                                rate2       = ls_service_rate-rate2
                                                rate3       = ls_service_rate-rate3
                                                rate4       = ls_service_rate-rate4
                                                rate5       = ls_service_rate-rate5
                                                rate6       = ls_service_rate-rate6
                                                rate7       = ls_service_rate-rate7
                                                rate8       = ls_service_rate-rate8
                                                geisorate   = ls_service_rate-geisorate
                                                pvtisorate  = ls_service_rate-pvtisorate
                                                nursrate    = ls_service_rate-nursrate
                                                paedwrdrate = ls_service_rate-paedwrdrate
                                                picurate    = ls_service_rate-picurate
                                                nicurate    = ls_service_rate-nicurate
                                                iculrate    = ls_service_rate-iculrate
                                                burnrate    = ls_service_rate-burnrate
                                                gedis       = ls_service_rate-gediS
                                                icudis      = ls_service_rate-icudis
                                                exedis      = ls_service_rate-exedis
                                                doudis      = ls_service_rate-doudis
                                                sindis      = ls_service_rate-sindis
                                                suidis      = ls_service_rate-suidis
                                                isodis      = ls_service_rate-isodis
                                                outdis      = ls_service_rate-outdis
                                                geisodis    = ls_service_rate-geisodis
                                                pvtisodis   = ls_service_rate-pvtisodis
                                                nursdis     = ls_service_rate-nursdis
                                                paedwrddis  = ls_service_rate-paedwrddis
                                                picudis     = ls_service_rate-picudis
                                                nicurdis    = ls_service_rate-nicurdis
                                                iculdis     = ls_service_rate-iculdis
                                                burndis     = ls_service_rate-burndis
                                                validfo     = fromdate
                                                validto     = todate
          )
      ) ).
            APPEND ls_service_excel TO lt_service_excel.
            CLEAR: ls_service_excel.
          ENDLOOP.
          " For Bed
          LOOP AT lt_bed_charges INTO DATA(ls_bed_charges)
          WHERE payer = ls_payer_hdr_excel-payer
          AND uhid = ls_payer_hdr_excel-uhid.
            DATA(frombdate) = convert_date( ls_bed_charges-validfo ).
            DATA(tobdate) = convert_date( ls_bed_charges-validto ).
            DATA(bloc) = to_upper( ls_bed_charges-location ).
            ls_bed_excel = VALUE #(
                                %cid_ref = ls_payer_hdr_excel-%cid
                                payer = ls_payer_hdr_excel-payer
                                uhid = ls_payer_hdr_excel-uhid
*                                      %is_draft = if_abap_behv=>mk-on
                                %target = VALUE #(
                                     (
                                       %cid = ls_payer_hdr_excel-payer && ls_payer_hdr_excel-uhid && ls_bed_charges-bedid && ls_bed_charges-bedtype && ls_bed_charges-ratetype
                                       && ls_bed_charges-slno
                                       %key-payer = ls_payer_hdr_excel-payer
                                       %key-uhid  = ls_payer_hdr_excel-uhid
                                       %key-bedid = ls_bed_charges-bedid
                                       %key-slno  = ls_bed_charges-slno
                                       location   = bloc
                                       bedtype   = ls_bed_charges-bedtype
                                       ratetype  = ls_bed_charges-ratetype
                                       cukyfield = 'INR'
                                       rate      = ls_bed_charges-rate
                                       disc      = ls_bed_charges-disc
                                       validfo     = frombdate
                                       validto     = tobdate
                                       )
                                       ) ).
            APPEND ls_bed_excel TO lt_bed_excel.
            CLEAR: ls_bed_excel.
          ENDLOOP.
          " For Doctor
          DATA(lv_createby) = CONV abp_creation_user( cl_abap_context_info=>get_user_alias( ) ).
          DATA(lv_createdate) = CONV abp_creation_tstmpl( cl_abap_context_info=>get_system_date( ) ).
          LOOP AT lt_doctor_fees INTO DATA(ls_doctor_fees)
          WHERE payer = ls_payer_hdr_excel-payer
          AND uhid = ls_payer_hdr_excel-uhid.
            DATA(fromdocdate) = convert_date( ls_doctor_fees-validfo ).
            DATA(todocdate) = convert_date( ls_doctor_fees-validto ).
            DATA(docloc) = to_upper( ls_doctor_fees-location ).

            ls_doctor_excel = VALUE #(
                                %cid_ref = ls_payer_hdr_excel-%cid
                                payer = ls_payer_hdr_excel-payer
                                uhid = ls_payer_hdr_excel-uhid
*                                      %is_draft = if_abap_behv=>mk-on
                                %target = VALUE #(
                                     (
                                       %cid = ls_payer_hdr_excel-payer && ls_payer_hdr_excel-uhid && ls_doctor_fees-dept && ls_doctor_fees-docid
                                       && ls_doctor_fees-slno
                                       %key-payer    = ls_payer_hdr_excel-payer
                                       %key-uhid     = ls_payer_hdr_excel-uhid
                                       %key-dept     = ls_doctor_fees-dept
                                       %key-docid    = ls_doctor_fees-docid
                                       %key-slno     = ls_doctor_fees-slno
                                       location      = docloc
                                       docname       = ls_doctor_fees-docname
                                       deptname      = ls_doctor_fees-deptname
                                       subdivision   = ls_doctor_fees-subdivision
                                       cukyfield     = 'INR'
                                       matnr         = ls_doctor_fees-matnr
                                       matdesc       = ls_doctor_fees-matdesc
                                       matgrp        = ls_doctor_fees-matgrp
                                       rate          = ls_doctor_fees-rate
                                       icurate       = ls_doctor_fees-icurate
                                       exerate       = ls_doctor_fees-exerate
                                       dourate       = ls_doctor_fees-dourate
                                       sinrate       = ls_doctor_fees-sinrate
                                       suirate       = ls_doctor_fees-suirate
                                       isorate       = ls_doctor_fees-isorate
                                       outrate       = ls_doctor_fees-outrate
                                       geisorate     = ls_doctor_fees-geisorate
                                       pvtisorate    = ls_doctor_fees-pvtisorate
                                       nursrate      = ls_doctor_fees-nursrate
                                       paedwrdrate   = ls_doctor_fees-paedwrdrate
                                       picurate      = ls_doctor_fees-picurate
                                       nicurate      = ls_doctor_fees-nicurate
                                       iculrate      = ls_doctor_fees-iculrate
                                       burnrate      = ls_doctor_fees-burnrate
                                       gedis         = ls_doctor_fees-gedis
                                       icudis        = ls_doctor_fees-icudis
                                       exedis        = ls_doctor_fees-exedis
                                       doudis        = ls_doctor_fees-doudis
                                       sindis        = ls_doctor_fees-sindis
                                       suidis        = ls_doctor_fees-suidis
                                       isodis        = ls_doctor_fees-isodis
                                       outdis        = ls_doctor_fees-outdis
                                       geisodis      = ls_doctor_fees-geisodis
                                       pvtisodis     = ls_doctor_fees-pvtisodis
                                       nursdis       = ls_doctor_fees-nursdis
                                       paedwrddis    = ls_doctor_fees-paedwrddis
                                       picudis       = ls_doctor_fees-picudis
                                       nicurdis      = ls_doctor_fees-nicurdis
                                       iculdis       = ls_doctor_fees-iculdis
                                       burndis       = ls_doctor_fees-burndis
                                       validfo       = fromdocdate
                                       validto       = todocdate
                                       zcreatedby    = lv_createby
                                       zcreatedat    = lv_createdate
                                       )
                                       ) ).
            APPEND ls_doctor_excel TO lt_doctor_excel.
            CLEAR: ls_doctor_excel.
          ENDLOOP.
          " For OT
          LOOP AT lt_ot_charges INTO DATA(ls_ot_charges)
          WHERE payer = ls_payer_hdr_excel-payer
          AND uhid = ls_payer_hdr_excel-uhid.
            DATA(lv_matnr_ot) = |{ ls_ot_charges-matnr ALPHA = IN }|.
            ls_ot_excel = VALUE #(
                                %cid_ref = ls_payer_hdr_excel-%cid
                                payer = ls_payer_hdr_excel-payer
                                uhid = ls_payer_hdr_excel-uhid
*                                      %is_draft = if_abap_behv=>mk-on
                                %target = VALUE #(
                                     (
                                       %cid = ls_payer_hdr_excel-payer && ls_payer_hdr_excel-uhid && ls_ot_charges-grade && ls_ot_charges-slno
                                       %key-payer = ls_payer_hdr_excel-payer
                                       %key-uhid  = ls_payer_hdr_excel-uhid
                                       %key-slno = ls_ot_charges-slno

                                       matnr = COND #( WHEN lv_matnr_ot IS NOT INITIAL THEN lv_matnr_ot )
                                       bratetype = ls_ot_charges-bratetype
                                       grade = ls_ot_charges-grade
                                       otcharge = ls_ot_charges-otcharge
                                       surfees = ls_ot_charges-surfees
                                       surassfees = ls_ot_charges-surassfees
                                       anaesthe = ls_ot_charges-anaesthe
                                       cukyfield = 'INR'

                                       )
                                       ) ).
            APPEND ls_ot_excel TO lt_ot_excel.
            CLEAR: ls_ot_excel.
          ENDLOOP.

          APPEND ls_payer_hdr_excel TO lt_payer_hdr_excel.
          CLEAR: ls_payer_hdr_excel.


        ENDLOOP.

        MODIFY ENTITIES OF zi_payer_rate_hd IN LOCAL MODE
        ENTITY zi_payer_rate_hd
        CREATE FIELDS ( payer uhid name ) WITH lt_payer_hdr_excel
        CREATE BY \_child

         "FROM lt_service_excel

          FIELDS
        ( payer  uhid   matnr  matdesc matgrp  slno  location form  rate rate1  rate2  rate3
          rate4  rate5  rate6  rate7   rate8 geisorate pvtisorate  nursrate
          paedwrdrate picurate  nicurate  iculrate burnrate
          gedis icudis exedis doudis
          sindis suidis isodis outdis
          geisodis    pvtisodis nursdis
          paedwrddis picudis nicurdis
          iculdis burndis validfo validto
          cuky_field ) WITH lt_service_excel
        CREATE BY \_bed  FIELDS
        ( payer uhid bedid slno  location bedtype ratetype rate disc validfo validto ) WITH lt_bed_excel
        CREATE BY \_doc  FIELDS
        ( payer uhid dept docid slno location docname deptname subdivision matnr  matdesc matgrp
          rate  icurate   exerate dourate sinrate suirate  isorate     outrate
          geisorate    pvtisorate   nursrate  paedwrdrate  picurate   nicurate     iculrate     burnrate
          gedis icudis    exedis  doudis  sindis  suidis   isodis      outdis
          geisodis pvtisodis nursdis  paedwrddis  picudis  nicurdis    iculdis     burndis  validfo   validto    cukyfield
         ) WITH lt_doctor_excel
        CREATE BY \_ot   FIELDS ( payer uhid slno matnr bratetype grade otcharge surfees surassfees anaesthe cukyfield ) WITH lt_ot_excel
        MAPPED DATA(lt_mapped_mu)
        FAILED DATA(lt_failed_mu)
        REPORTED DATA(lt_reported_mu).

      ENDIF.

    ENDIF.
  ENDMETHOD.
  METHOD convert_date.
    IF strlen( iv_date ) = 10.
      DATA: new_date TYPE c LENGTH 8,
            day(2),
            month(2),
            year(4).

      day(2) = iv_date(2).
      month(2) = iv_date+3(2).
      year(4) = iv_date+6(4).
      new_date = |{ year }| &&  |{ month }| && |{ day }|.
      ev_date = CONV #( new_date ).
    ELSE.
      DATA(lv_message) =  |Formatting error in Excel Date(DD.MM.YYYY).|.
    ENDIF.
  ENDMETHOD.

  METHOD get_global_authorizations.
  ENDMETHOD.

  METHOD CheckDateRange.

*    READ ENTITIES OF zi_payer_rate_hd IN LOCAL MODE
*    ENTITY zi_payer_rate_hd BY \_child ALL FIELDS
*    WITH CORRESPONDING #( keys )
*    RESULT DATA(lt_service).
*
*    READ ENTITIES OF zi_payer_rate_hd IN LOCAL MODE
*    ENTITY zi_payer_rate_hd BY \_bed ALL FIELDS
*    WITH CORRESPONDING #( keys )
*    RESULT DATA(lt_bed).
*
*    READ ENTITIES OF zi_payer_rate_hd IN LOCAL MODE
*    ENTITY zi_payer_rate_hd BY \_doc ALL FIELDS
*    WITH CORRESPONDING #( keys )
*    RESULT DATA(lt_doctor).
*
*    READ ENTITIES OF zi_payer_rate_hd IN LOCAL MODE
*    ENTITY zi_payer_rate_hd BY \_ot ALL FIELDS
*    WITH CORRESPONDING #( keys )
*    RESULT DATA(lt_ot).
*
*    DATA : report_error LIKE LINE OF reported-zi_payer_rate_item,
*           failed_error LIKE LINE OF failed-zi_payer_rate_item.
*
*    LOOP AT lt_service INTO DATA(ls_service).
*
*      SELECT SINGLE * FROM zpayer_rate_itm
*      WHERE payer = @ls_service-payer
*      AND uhid = @ls_service-uhid
*      AND matnr = @ls_service-matnr
*      INTO @DATA(ls_service_date).
*
*      IF ( ls_service-validfo BETWEEN ls_service_date-validfo AND ls_service_date-validto OR
*           ls_service-validto BETWEEN ls_service_date-validfo AND ls_service_date-validto OR
*           ls_service_date-validfo BETWEEN ls_service-validfo AND ls_service-validto )
*           AND ls_service-matnr = ls_service_date-matnr.
*
*        DATA error_name TYPE sxco_ad_object_name.
*        failed_error-%key = ls_service-%key.
*        report_error-%element-%field-matnr = if_abap_behv=>mk-on.
*        error_name =  'MATNR'.
*        DATA(error_label) = CONV string( '' ).
*        TRY.
*            error_label = xco_cp_abap_repository=>object->dtel->for( |MATNR| )->content( )->get_heading_field_label(  )-text.
*          CATCH cx_root.
*            error_label = error_name.
*        ENDTRY.
*        report_error-%msg = new_message_with_text(
*                                                     severity = if_abap_behv_message=>severity-error
*                                                     text       = |{ ls_service-matnr } Already exist in date range | ).
*        APPEND report_error  TO reported-zi_payer_rate_item.
*        CLEAR: report_error.
*        APPEND failed_error TO failed-zi_payer_rate_item.
*        CLEAR: failed_error.
*
*      ENDIF.
*
*    ENDLOOP.

  ENDMETHOD.

ENDCLASS.
