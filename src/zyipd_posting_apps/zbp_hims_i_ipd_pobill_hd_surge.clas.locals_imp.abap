CLASS lhc_zhims_i_ipd_postbill_su_2 DEFINITION INHERITING FROM cl_abap_behavior_handler.

  PRIVATE SECTION.

    METHODS get_instance_features FOR INSTANCE FEATURES
      IMPORTING keys REQUEST requested_features FOR zhims_i_ipd_postbill_surg_role RESULT result.

    METHODS get_instance_authorizations FOR INSTANCE AUTHORIZATION
      IMPORTING keys REQUEST requested_authorizations FOR zhims_i_ipd_postbill_surg_role RESULT result.

    METHODS get_global_authorizations FOR GLOBAL AUTHORIZATION
      IMPORTING REQUEST requested_authorizations FOR zhims_i_ipd_postbill_surg_role RESULT result.

    METHODS canceldoctor FOR MODIFY
      IMPORTING keys FOR ACTION zhims_i_ipd_postbill_surg_role~canceldoctor.

    METHODS cal_amt FOR DETERMINE ON MODIFY
      IMPORTING keys FOR zhims_i_ipd_postbill_surg_role~cal_amt.

ENDCLASS.

CLASS lhc_zhims_i_ipd_postbill_su_2 IMPLEMENTATION.

  METHOD get_instance_features.
  ENDMETHOD.

  METHOD get_instance_authorizations.
  ENDMETHOD.

  METHOD get_global_authorizations.
  ENDMETHOD.

  METHOD canceldoctor.
    TYPES: BEGIN OF ty_total,
             cancelamt TYPE zhims_i_ipd_surg_hdr-cancelamt,
             surgamt   TYPE zhims_i_ipd_surg_hdr-surgeon,
             anesamt   TYPE zhims_i_ipd_surg_hdr-anesthetist,
             asisamt   TYPE zhims_i_ipd_surg_hdr-assistant,
             othamt    TYPE zhims_i_ipd_surg_hdr-othspc,
             cuky      TYPE zhims_i_ipd_surg_hdr-cukyfield,
           END OF ty_total.
    DATA: lt_total TYPE TABLE OF ty_total.

    DATA : cancel TYPE zhims_i_ipd_surg_role_i-cancel.
    DATA : cancel_rsn TYPE zhims_i_ipd_surg_role_i-cancelrsn.
    DATA : remarks TYPE zhims_i_ipd_surg_role_i-remarks.

    DATA: lv_net    TYPE   zhims_i_ipd_surg_hdr-netamt,
          lv_surg   TYPE zhims_i_ipd_surg_hdr-surgeon,
          lv_assis  TYPE zhims_i_ipd_surg_hdr-assistant,
          lv_anes   TYPE zhims_i_ipd_surg_hdr-anesthetist,
          lv_oth    TYPE zhims_i_ipd_surg_hdr-othspc,
          lv_cancel TYPE zhims_i_ipd_surg_hdr-cancelamt.

    DATA: wa_surg   TYPE zhims_i_ipd_surg_hdr-surgeon,
          wa_assis  TYPE zhims_i_ipd_surg_hdr-assistant,
          wa_anes   TYPE zhims_i_ipd_surg_hdr-anesthetist,
          wa_oth    TYPE zhims_i_ipd_surg_hdr-othspc,
          wa_cancel TYPE zhims_i_ipd_surg_hdr-cancelamt.

    DATA: ls_surg  TYPE zhims_i_ipd_surg_hdr-surgeon,
          ls_assis TYPE zhims_i_ipd_surg_hdr-assistant,
          ls_anes  TYPE zhims_i_ipd_surg_hdr-anesthetist,
          ls_oth   TYPE zhims_i_ipd_surg_hdr-othspc.

    READ ENTITIES OF zhims_i_ipd_pobill_hd_surgery IN LOCAL MODE
    ENTITY  zhims_i_ipd_probill_surg_dtls ALL FIELDS WITH
    CORRESPONDING #( keys )
    RESULT DATA(it_hdr).

    READ ENTITIES OF zhims_i_ipd_pobill_hd_surgery IN LOCAL MODE
    ENTITY  zhims_i_ipd_probill_surg_dtls BY \_surgro ALL FIELDS WITH
    CORRESPONDING #( keys )
    RESULT DATA(it_role).

    DATA(lt_keys) = keys.

    IF lt_keys IS NOT INITIAL.
      DATA(ls_key) = lt_keys[ 1 ].
      cancel = 'CANCEL'.
      cancel_rsn = ls_key-%param-cancel_reson.
      remarks    = ls_key-%param-remarks.
*    DATA(valid_date) = cl_abap_context_info=>get_system_date( ).
      TRY.
          DATA(time_zone1) = cl_abap_context_info=>get_user_time_zone( ).
        CATCH cx_abap_context_info_error.
          "handle exception
      ENDTRY.
      GET TIME STAMP FIELD DATA(systime1).
      CONVERT TIME STAMP systime1 TIME ZONE time_zone1 INTO TIME DATA(systime_local).
      CONVERT TIME STAMP systime1 TIME ZONE time_zone1 INTO DATE DATA(valid_date).
      TRY.
          DATA(username)   = cl_abap_context_info=>get_user_description( ).
        CATCH cx_abap_context_info_error.
          "handle exception
      ENDTRY.

      MODIFY ENTITY IN LOCAL MODE zhims_i_ipd_postbill_surg_role
         UPDATE FIELDS ( cancel cancel_rsn remarks candt cancelby )
         WITH VALUE #( FOR ls_item IN it_role (
                         %key = ls_item-%key
                         %is_draft = ls_item-%is_draft
                         cancel = cancel
                         cancel_rsn   = cancel_rsn
                         remarks   = remarks
                         candt = valid_date
                         cancelby = username
                     %control = VALUE #(
                    cancel    = if_abap_behv=>mk-on
                    cancel_rsn   = if_abap_behv=>mk-on
                    remarks   = if_abap_behv=>mk-on
                    candt    = if_abap_behv=>mk-on
                    cancelby = if_abap_behv=>mk-on

                   ) ) )
                   FAILED DATA(can_failed)
                   REPORTED DATA(can_reported) .

    ENDIF.

    SELECT FROM zvh_role_play FIELDS value_position, value_low, text INTO TABLE @DATA(it_vh).
    SORT: it_vh BY value_position.
*it_vh[ 1 ]-text
    DATA(surgent) = to_upper( it_vh[ 1 ]-text ) .
    DATA(anth) = to_upper( it_vh[ 2 ]-text ) .
    DATA(assi) = to_upper( it_vh[ 3 ]-text ) .
    DATA(oth) = to_upper( it_vh[ 4 ]-text ) .
    DATA(pead) = to_upper( it_vh[ 5 ]-text ).
    DATA(card) = to_upper( it_vh[ 6 ]-text ).
    DATA(tran) = to_upper( it_vh[ 7 ]-text ).

    LOOP AT it_hdr INTO DATA(ls_hdr).
      LOOP AT it_role INTO DATA(ls_role).
        IF cancel IS NOT INITIAL.
          IF ls_role-rolepl = surgent .
            lv_surg = ls_role-fees.
          ELSEIF ls_role-rolepl = anth.
            lv_anes = ls_role-fees.
          ELSEIF ls_role-rolepl = assi.
            lv_assis = ls_role-fees.
          ELSEIF ls_role-rolepl = oth.
            lv_oth = ls_role-fees.
          ELSEIF ls_role-rolepl = pead.
            lv_oth = ls_role-fees.
          ELSEIF ls_role-rolepl = card.
            lv_oth = ls_role-fees.
          ELSEIF ls_role-rolepl = tran.
            lv_oth = ls_role-fees.
          ENDIF.

          APPEND VALUE #(
                            surgamt = lv_surg
                            anesamt = lv_anes
                            asisamt = lv_assis
                            othamt  = lv_oth
                            cuky = 'INR'  )
              TO lt_total.
*
          CLEAR: lv_surg, lv_anes, lv_assis, lv_oth.
*
          LOOP AT lt_total INTO DATA(ls_total).
            wa_surg += ls_total-surgamt.
            wa_anes += ls_total-anesamt.
            wa_assis += ls_total-asisamt.
            wa_oth += ls_total-othamt.
          ENDLOOP.
*
          ls_surg = ls_hdr-surgeon - wa_surg.
          ls_anes = ls_hdr-anesthetist - wa_anes.
          ls_assis = ls_hdr-assistant - wa_assis.
          ls_oth = ls_hdr-othspc - wa_oth.
          lv_cancel = wa_surg + wa_anes + wa_assis + wa_oth.
          lv_net = ls_hdr-netamt - lv_cancel.

        ENDIF.
*      ENDLOOP.
*    ENDLOOP.

        MODIFY ENTITIES OF zhims_i_ipd_pobill_hd_surgery IN LOCAL MODE
        ENTITY zhims_i_ipd_probill_surg_dtls
        UPDATE FIELDS ( surgeon anesthetist assistant othspc netamt cancelamt )
        WITH VALUE #(  (
                             %key        = ls_hdr-%key
                             %is_draft   = ls_hdr-%is_draft
                             surgeon     = ls_surg
                             anesthetist = ls_anes
                             assistant   = ls_assis
                             othspc      = ls_oth
                             netamt      = lv_net
                             cancelamt   = lv_cancel

                         %control = VALUE #(
                        surgeon     = if_abap_behv=>mk-on
                        anesthetist = if_abap_behv=>mk-on
                        assistant   = if_abap_behv=>mk-on
                        othspc      = if_abap_behv=>mk-on
                        netamt      = if_abap_behv=>mk-on
                        cancelamt   = if_abap_behv=>mk-on

                        ) ) )
                       FAILED DATA(failed_error)
                       REPORTED DATA(reported_error) .

      ENDLOOP.
    ENDLOOP.
  ENDMETHOD.

  METHOD cal_amt.
    DATA : it_surg TYPE STANDARD TABLE OF zhims_i_ipd_surg_hdr WITH UNIQUE SORTED KEY key COMPONENTS patientid admid sydate.
    it_surg = CORRESPONDING #( keys DISCARDING DUPLICATES MAPPING patientid = patientid admid = admid sydate = sydate ).

    MODIFY ENTITIES OF zhims_i_ipd_pobill_hd_surgery IN LOCAL MODE
    ENTITY zhims_i_ipd_probill_surg_dtls
    EXECUTE calculate_amount
*    FROM CORRESPONDING #( keys ).
    FROM VALUE #( ( patientid = keys[ 1 ]-patientid ) ( admid = keys[ 1 ]-admid ) ( sydate = keys[ 1 ]-sydate )  ).

  ENDMETHOD.

ENDCLASS.

CLASS lhc_zhims_i_ipd_postbill_su_1 DEFINITION INHERITING FROM cl_abap_behavior_handler.

  PRIVATE SECTION.

    METHODS get_instance_features FOR INSTANCE FEATURES
      IMPORTING keys REQUEST requested_features FOR zhims_i_ipd_postbill_surg_mate RESULT result.

    METHODS get_instance_authorizations FOR INSTANCE AUTHORIZATION
      IMPORTING keys REQUEST requested_authorizations FOR zhims_i_ipd_postbill_surg_mate RESULT result.

    METHODS get_global_authorizations FOR GLOBAL AUTHORIZATION
      IMPORTING REQUEST requested_authorizations FOR zhims_i_ipd_postbill_surg_mate RESULT result.

    METHODS cancelot FOR MODIFY
      IMPORTING keys FOR ACTION zhims_i_ipd_postbill_surg_mate~cancelot.

    METHODS cal_amt FOR DETERMINE ON MODIFY
      IMPORTING keys FOR zhims_i_ipd_postbill_surg_mate~cal_amt.

ENDCLASS.

CLASS lhc_zhims_i_ipd_postbill_su_1 IMPLEMENTATION.

  METHOD get_instance_features.
  ENDMETHOD.

  METHOD get_instance_authorizations.
  ENDMETHOD.

  METHOD get_global_authorizations.
  ENDMETHOD.

  METHOD cancelot.
    TYPES: BEGIN OF ty_total,
             cancelamt TYPE zhims_i_ipd_surg_hdr-cancelamt,
             cuky      TYPE zhims_i_ipd_surg_hdr-cukyfield,
           END OF ty_total.

    DATA: lt_total TYPE TABLE OF ty_total.

    DATA : cancel TYPE zhims_i_ipd_surg_mate_i-cancel.
    DATA : cancel_rsn TYPE zhims_i_ipd_surg_mate_i-cancelrsn.
    DATA : remarks TYPE zhims_i_ipd_surg_mate_i-remarks.

    DATA: lv_net    TYPE   zhims_i_ipd_surg_hdr-netamt,
          lv_cancel TYPE zhims_i_ipd_surg_hdr-cancelamt.

    DATA: wa_cancel TYPE zhims_i_ipd_surg_hdr-cancelamt.

    READ ENTITIES OF zhims_i_ipd_pobill_hd_surgery IN LOCAL MODE
    ENTITY  zhims_i_ipd_probill_surg_dtls ALL FIELDS WITH
    CORRESPONDING #( keys )
    RESULT DATA(it_hdr).

    READ ENTITIES OF zhims_i_ipd_pobill_hd_surgery IN LOCAL MODE
    ENTITY  zhims_i_ipd_probill_surg_dtls BY \_surgma ALL FIELDS WITH
    CORRESPONDING #( keys )
    RESULT DATA(it_mate).

    DATA(lt_keys) = keys.

    IF lt_keys IS NOT INITIAL.
      DATA(ls_key) = lt_keys[ 1 ].
      cancel = 'CANCEL'.
      cancel_rsn = ls_key-%param-cancel_reson.
      remarks    = ls_key-%param-remarks.
*    DATA(valid_date) = cl_abap_context_info=>get_system_date( ).
      TRY.
          DATA(time_zone1) = cl_abap_context_info=>get_user_time_zone( ).
        CATCH cx_abap_context_info_error.
          "handle exception
      ENDTRY.
      GET TIME STAMP FIELD DATA(systime1).
      CONVERT TIME STAMP systime1 TIME ZONE time_zone1 INTO TIME DATA(systime_local).
      CONVERT TIME STAMP systime1 TIME ZONE time_zone1 INTO DATE DATA(valid_date).
      TRY.
          DATA(username)   = cl_abap_context_info=>get_user_description( ).
        CATCH cx_abap_context_info_error.
          "handle exception
      ENDTRY.

      MODIFY ENTITY IN LOCAL MODE zhims_i_ipd_postbill_surg_mate
         UPDATE FIELDS ( cancel cancel_rsn remarks candt cancelby )
         WITH VALUE #( FOR ls_item IN it_mate (
                         %key      = ls_item-%key
                         %is_draft = ls_item-%is_draft
                         cancel    = cancel
                         cancel_rsn = cancel_rsn
                         remarks   = remarks
                         candt     = valid_date
                         cancelby  = username
                     %control = VALUE #(

                    cancel    = if_abap_behv=>mk-on
                    cancel_rsn = if_abap_behv=>mk-on
                    remarks   = if_abap_behv=>mk-on
                    candt     = if_abap_behv=>mk-on
                    cancelby  = if_abap_behv=>mk-on

                   ) ) )
                   FAILED DATA(can_failed)
                   REPORTED DATA(can_reported) .

    ENDIF.

    LOOP AT it_hdr INTO DATA(ls_hdr).
      LOOP AT it_mate INTO DATA(ls_mate).
        IF cancel IS NOT INITIAL.
          lv_cancel = ls_mate-rate.
        ELSE.
          lv_cancel = 0.
        ENDIF.
        APPEND VALUE #(
                          cancelamt = lv_cancel
                          cuky = 'INR'  )
            TO lt_total.

        CLEAR: lv_cancel.

        LOOP AT lt_total INTO DATA(ls_total).
          wa_cancel += ls_total-cancelamt.

        ENDLOOP.

        lv_net = ls_hdr-netamt - wa_cancel.

      ENDLOOP.
    ENDLOOP.

    MODIFY ENTITIES OF zhims_i_ipd_pobill_hd_surgery IN LOCAL MODE
    ENTITY zhims_i_ipd_probill_surg_dtls
    UPDATE FIELDS ( netamt cancelamt )
    WITH VALUE #(  (
                         %key         = ls_hdr-%key
                         %is_draft    = ls_hdr-%is_draft
                         netamt       = lv_net
                         cancelamt    = wa_cancel

                     %control = VALUE #(
                    netamt      = if_abap_behv=>mk-on
                    cancelamt   = if_abap_behv=>mk-on

                    ) ) )

                   FAILED DATA(failed_error)
                   REPORTED DATA(reported_error) .

  ENDMETHOD.

  METHOD cal_amt.
    DATA : it_surg TYPE STANDARD TABLE OF zhims_i_ipd_surg_hdr WITH UNIQUE SORTED KEY key COMPONENTS patientid admid sydate.
    it_surg = CORRESPONDING #( keys DISCARDING DUPLICATES MAPPING patientid = patientid admid = admid sydate = sydate ).

    MODIFY ENTITIES OF zhims_i_ipd_pobill_hd_surgery  IN LOCAL MODE
    ENTITY zhims_i_ipd_probill_surg_dtls
    EXECUTE calculate_amount
    FROM VALUE #( ( patientid = keys[ 1 ]-patientid ) ( admid = keys[ 1 ]-admid ) ( sydate = keys[ 1 ]-sydate )  ).

  ENDMETHOD.

ENDCLASS.

CLASS lhc_zhims_i_ipd_postbill_surg_ DEFINITION INHERITING FROM cl_abap_behavior_handler.

  PRIVATE SECTION.

    METHODS get_instance_features FOR INSTANCE FEATURES
      IMPORTING keys REQUEST requested_features FOR zhims_i_ipd_postbill_surg_drug RESULT result.

    METHODS get_instance_authorizations FOR INSTANCE AUTHORIZATION
      IMPORTING keys REQUEST requested_authorizations FOR zhims_i_ipd_postbill_surg_drug RESULT result.

    METHODS get_global_authorizations FOR GLOBAL AUTHORIZATION
      IMPORTING REQUEST requested_authorizations FOR zhims_i_ipd_postbill_surg_drug RESULT result.

    METHODS canceldrug FOR MODIFY
      IMPORTING keys FOR ACTION zhims_i_ipd_postbill_surg_drug~canceldrug.

    METHODS cal_amt FOR DETERMINE ON MODIFY
      IMPORTING keys FOR zhims_i_ipd_postbill_surg_drug~cal_amt.

    METHODS mandatory_field_check FOR VALIDATE ON SAVE
      IMPORTING keys FOR zhims_i_ipd_postbill_surg_drug~mandatory_field_check.

ENDCLASS.

CLASS lhc_zhims_i_ipd_postbill_surg_ IMPLEMENTATION.

  METHOD get_instance_features.
    READ ENTITIES OF zhims_i_ipd_pobill_hd_surgery IN LOCAL MODE
        ENTITY  zhims_i_ipd_probill_surg_dtls
        ALL FIELDS WITH CORRESPONDING #( keys )
        RESULT DATA(it_hdr).

    READ ENTITIES OF zhims_i_ipd_pobill_hd_surgery IN LOCAL MODE
    ENTITY  zhims_i_ipd_probill_surg_dtls BY \_surgdr
    ALL FIELDS WITH CORRESPONDING #( keys )
    RESULT DATA(it_drug).

    LOOP AT it_hdr INTO DATA(wa_hdr).
      LOOP AT it_drug INTO DATA(wa_drug).

        SELECT SINGLE * FROM zipd_discharge
         WHERE zpatientid = @wa_drug-patientid
         AND zadmissionid = @wa_drug-admid
         INTO @DATA(ls_discharge).

        APPEND VALUE #(
          %tky = wa_drug-%tky

           %action-canceldrug  = COND #( WHEN wa_drug-cancel IS INITIAL
*                                         AND wa_hdr-medmovdoc IS INITIAL
*                                         AND ls_discharge-zdischargeid IS INITIAL
                                         AND wa_drug-%is_draft = if_abap_behv=>mk-off
                                         THEN if_abap_behv=>fc-o-enabled
                                         ELSE if_abap_behv=>fc-o-disabled )

                    ) TO result.
      ENDLOOP.
    ENDLOOP.
  ENDMETHOD.

  METHOD get_instance_authorizations.
  ENDMETHOD.

  METHOD get_global_authorizations.
  ENDMETHOD.

  METHOD canceldrug.
    TYPES: BEGIN OF ty_total,
             cancelamt TYPE zhims_i_ipd_surg_hdr-cancelamt,
             cuky      TYPE zhims_i_ipd_surg_hdr-cukyfield,
           END OF ty_total.
    DATA: lt_total TYPE TABLE OF ty_total.

    DATA : cancel TYPE zhims_i_ipd_surg_drug_i-cancel.
    DATA : cancel_rsn TYPE zhims_i_ipd_surg_drug_i-cancelrsn.
    DATA : remarks TYPE zhims_i_ipd_surg_drug_i-remarks.

    DATA: lv_net    TYPE zhims_i_ipd_surg_hdr-netamt,
          lv_drug   TYPE zhims_i_ipd_surg_hdr-drugamt,
          lv_cancel TYPE zhims_i_ipd_surg_hdr-cancelamt.

    DATA: wa_cancel TYPE zhims_i_ipd_surg_hdr-cancelamt.

    READ ENTITIES OF zhims_i_ipd_pobill_hd_surgery IN LOCAL MODE
    ENTITY  zhims_i_ipd_probill_surg_dtls  ALL FIELDS WITH
    CORRESPONDING #( keys )
    RESULT DATA(it_hdr).

    READ ENTITIES OF zhims_i_ipd_pobill_hd_surgery IN LOCAL MODE
    ENTITY  zhims_i_ipd_probill_surg_dtls BY \_surgdr ALL FIELDS WITH
    CORRESPONDING #( keys )
    RESULT DATA(it_drug).

    DATA(lt_keys) = keys.

    IF lt_keys IS NOT INITIAL.
      DATA(ls_key) = lt_keys[ 1 ].
      cancel = 'CANCEL'.
      cancel_rsn = ls_key-%param-cancel_reson.
      remarks    = ls_key-%param-remarks.
*    DATA(valid_date) = cl_abap_context_info=>get_system_date( ).
      TRY.
          DATA(time_zone1) = cl_abap_context_info=>get_user_time_zone( ).
        CATCH cx_abap_context_info_error.
          "handle exception
      ENDTRY.
      GET TIME STAMP FIELD DATA(systime1).
      CONVERT TIME STAMP systime1 TIME ZONE time_zone1 INTO TIME DATA(systime_local).
      CONVERT TIME STAMP systime1 TIME ZONE time_zone1 INTO DATE DATA(valid_date).
      TRY.
          DATA(username)   = cl_abap_context_info=>get_user_description( ).
        CATCH cx_abap_context_info_error.
          "handle exception
      ENDTRY.

      MODIFY ENTITY IN LOCAL MODE zhims_i_ipd_postbill_surg_drug
         UPDATE FIELDS ( cancel cancel_rsn remarks candt cancelby )
         WITH VALUE #( FOR ls_drug IN it_drug (
                         %key      = ls_drug-%key
                         %is_draft = ls_drug-%is_draft
                         cancel    = cancel
                         cancel_rsn = cancel_rsn
                         remarks   = remarks
                         candt = valid_date
                         cancelby = username
                     %control = VALUE #(

                    cancel    = if_abap_behv=>mk-on
                    cancel_rsn = if_abap_behv=>mk-on
                    remarks   = if_abap_behv=>mk-on
                    candt    = if_abap_behv=>mk-on
                    cancelby = if_abap_behv=>mk-on

                   ) ) )
                   FAILED DATA(can_failed)
                   REPORTED DATA(can_reported) .

    ENDIF.

    LOOP AT it_hdr INTO DATA(ls_hdr).
      LOOP AT it_drug INTO DATA(ls_item).
        IF cancel IS NOT INITIAL.
          lv_cancel = ( ls_item-rate * ls_item-quan ).
        ELSE.
          lv_cancel = 0.
        ENDIF.
        APPEND VALUE #(
                          cancelamt = lv_cancel
                          cuky = 'INR'  )
            TO lt_total.

        CLEAR: lv_cancel.

        LOOP AT lt_total INTO DATA(ls_total).
          wa_cancel += ls_total-cancelamt.

        ENDLOOP.

        lv_drug = ls_hdr-drugamt - wa_cancel.
        lv_net = ls_hdr-netamt - wa_cancel.

      ENDLOOP.
    ENDLOOP.

    MODIFY ENTITIES OF zhims_i_ipd_pobill_hd_surgery IN LOCAL MODE
    ENTITY zhims_i_ipd_probill_surg_dtls
    UPDATE FIELDS ( netamt drugamt cancelamt )
    WITH VALUE #(  (
                         %key         = ls_hdr-%key
                         %is_draft    = ls_hdr-%is_draft
                         netamt       = lv_net
                         drugamt      = lv_drug
                         cancelamt    = wa_cancel

                     %control = VALUE #(
                    netamt      = if_abap_behv=>mk-on
                    drugamt      = if_abap_behv=>mk-on
                    cancelamt   = if_abap_behv=>mk-on

                    ) ) )

                   FAILED DATA(failed_error)
                   REPORTED DATA(reported_error) .

  ENDMETHOD.

  METHOD cal_amt.
    DATA : it_surg TYPE STANDARD TABLE OF zhims_i_ipd_surg_hdr WITH UNIQUE SORTED KEY key COMPONENTS patientid admid sydate.
    it_surg = CORRESPONDING #( keys DISCARDING DUPLICATES MAPPING patientid = patientid admid = admid sydate = sydate ).

    MODIFY ENTITIES OF zhims_i_ipd_pobill_hd_surgery  IN LOCAL MODE
    ENTITY zhims_i_ipd_probill_surg_dtls
    EXECUTE calculate_amount
    FROM VALUE #( ( patientid = keys[ 1 ]-patientid ) ( admid = keys[ 1 ]-admid ) ( sydate = keys[ 1 ]-sydate )  ).
  ENDMETHOD.

  METHOD mandatory_field_check.
    DATA permission_request TYPE STRUCTURE FOR PERMISSIONS REQUEST zhims_i_ipd_postbill_surg_drug.
    DATA reported_patient LIKE LINE OF reported-zhims_i_ipd_postbill_surg_drug.
    DATA(description_permission_request) = CAST cl_abap_structdescr( cl_abap_typedescr=>describe_by_data_ref( REF #( permission_request-%field ) ) ).
    DATA(components_permission_request) = description_permission_request->get_components(  ).

    LOOP AT components_permission_request INTO DATA(component_permission_request).
      permission_request-%field-(component_permission_request-name) = if_abap_behv=>mk-on.
    ENDLOOP.

    " Get current field values
    READ ENTITIES OF zhims_i_ipd_pobill_hd_surgery IN LOCAL MODE
    ENTITY zhims_i_ipd_postbill_surg_drug
    ALL FIELDS
    WITH CORRESPONDING #( keys )
    RESULT DATA(entities).

    LOOP AT entities INTO DATA(entity).

      GET PERMISSIONS ONLY INSTANCE FEATURES ENTITY zhims_i_ipd_postbill_surg_drug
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

          APPEND VALUE #( %tky = entity-%tky ) TO failed-zhims_i_ipd_postbill_surg_drug.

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

          APPEND reported_patient  TO reported-zhims_i_ipd_postbill_surg_drug.

        ENDIF.
      ENDLOOP.

    ENDLOOP.
  ENDMETHOD.

ENDCLASS.

CLASS lhc_zhims_i_ipd_probill_surg_d DEFINITION INHERITING FROM cl_abap_behavior_handler.

  PRIVATE SECTION.

    METHODS set_valid_date FOR DETERMINE ON MODIFY
      IMPORTING keys FOR zhims_i_ipd_probill_surg_dtls~set_valid_date.

    METHODS mandatory_field FOR VALIDATE ON SAVE
      IMPORTING keys FOR zhims_i_ipd_probill_surg_dtls~mandatory_field.
    METHODS earlynumbering_cba_surgpr FOR NUMBERING
      IMPORTING entities FOR CREATE zhims_i_ipd_probill_surg_dtls\_surgpr.
    METHODS earlynumbering_cba_surgdr FOR NUMBERING
      IMPORTING entities FOR CREATE zhims_i_ipd_probill_surg_dtls\_surgdr.

    METHODS calculate_amount FOR MODIFY
      IMPORTING keys FOR ACTION zhims_i_ipd_probill_surg_dtls~calculate_amount.
    METHODS get_instance_features FOR INSTANCE FEATURES
      IMPORTING keys REQUEST requested_features FOR zhims_i_ipd_probill_surg_dtls RESULT result.

    METHODS earlynumbering_cba_surgma FOR NUMBERING
      IMPORTING entities FOR CREATE zhims_i_ipd_probill_surg_dtls\_surgma.

    METHODS earlynumbering_cba_surgro FOR NUMBERING
      IMPORTING entities FOR CREATE zhims_i_ipd_probill_surg_dtls\_surgro.

ENDCLASS.

CLASS lhc_zhims_i_ipd_probill_surg_d IMPLEMENTATION.

  METHOD calculate_amount.

    TYPES: BEGIN OF ty_total,
             surg      TYPE zhims_i_ipd_probill_surg_dtls-surgeon,
             anesth    TYPE zhims_i_ipd_probill_surg_dtls-anesthetist,
             assist    TYPE zhims_i_ipd_probill_surg_dtls-assistant,
             other     TYPE zhims_i_ipd_probill_surg_dtls-othspc,
             drugamt   TYPE zhims_i_ipd_probill_surg_dtls-drugamt,
             matamt    TYPE zhims_i_ipd_probill_surg_dtls-drugamt,
             totalamt  TYPE zhims_i_ipd_probill_surg_dtls-netamt,
             cancelamt TYPE zhims_i_ipd_probill_surg_dtls-cancelamt,
             cuky      TYPE zhims_i_ipd_probill_surg_dtls-cuky_field,
           END OF ty_total.

    DATA: lt_total TYPE TABLE OF ty_total.

    DATA: lv_surg_fees TYPE zhims_i_ipd_surg_hdr-surgeon,
          lv_anesth    TYPE zhims_i_ipd_surg_hdr-anesthetist,
          lv_assist    TYPE zhims_i_ipd_surg_hdr-assistant,
          lv_other     TYPE zhims_i_ipd_surg_hdr-othspc,
          lv_drug_amt  TYPE zhims_i_ipd_surg_hdr-drugamt,
          lv_total_amt TYPE zhims_i_ipd_surg_hdr-netamt,
          lv_cancel    TYPE zhims_i_ipd_surg_hdr-cancelamt,
          lv_cuky      TYPE zhims_i_ipd_surg_hdr-cukyfield.

    DATA: wa_surg_fees TYPE zhims_i_ipd_surg_hdr-surgeon,
          wa_anesth    TYPE zhims_i_ipd_surg_hdr-anesthetist,
          wa_assist    TYPE zhims_i_ipd_surg_hdr-assistant,
          wa_other     TYPE zhims_i_ipd_surg_hdr-othspc,
          wa_drug_amt  TYPE zhims_i_ipd_surg_hdr-drugamt,
          wa_cancel    TYPE zhims_i_ipd_surg_hdr-cancelamt,
          wa_cuky      TYPE zhims_i_ipd_surg_hdr-cukyfield.

    DATA: lv_rate TYPE p LENGTH 10 DECIMALS 2.
    DATA temp_keys LIKE keys.

    IF keys IS NOT INITIAL.
      temp_keys = VALUE #( ( %cid_ref = keys[ 1 ]-%cid_ref %is_draft = if_abap_behv=>mk-on patientid = keys[ 1 ]-patientid
                                admid = keys[ 2 ]-admid sydate = keys[ 3 ]-sydate ) ).
    ENDIF.

    READ ENTITIES OF zhims_i_ipd_pobill_hd_surgery IN LOCAL MODE
    ENTITY zhims_i_ipd_probill_surg_dtls ALL FIELDS
    WITH CORRESPONDING #( temp_keys )
    RESULT DATA(it_final).

    READ ENTITIES OF zhims_i_ipd_pobill_hd_surgery IN LOCAL MODE
    ENTITY zhims_i_ipd_probill_surg_dtls BY \_surgro ALL FIELDS
*    FIELDS ( Rolepl Fees CukyField )
    WITH CORRESPONDING #( it_final )
    RESULT DATA(it_role).

    READ ENTITIES OF zhims_i_ipd_pobill_hd_surgery IN LOCAL MODE
    ENTITY zhims_i_ipd_probill_surg_dtls BY \_surgdr ALL FIELDS
*    FIELDS ( Rate Quan CukyField UnitField )
    WITH CORRESPONDING #( it_final )
    RESULT DATA(it_drug).

    READ ENTITIES OF zhims_i_ipd_pobill_hd_surgery IN LOCAL MODE
    ENTITY zhims_i_ipd_probill_surg_dtls BY \_surgma ALL FIELDS
*    FIELDS ( Rate Cuky )
    WITH CORRESPONDING #( it_final )
    RESULT DATA(it_mate).

    SELECT FROM zvh_role_play FIELDS value_position, value_low, text INTO TABLE @DATA(it_vh).
    SORT: it_vh BY value_position.
*it_vh[ 1 ]-text
    DATA(surgent) = to_upper( it_vh[ 1 ]-text ) .
    DATA(anth) = to_upper( it_vh[ 2 ]-text ) .
    DATA(assi) = to_upper( it_vh[ 3 ]-text ) .
    DATA(oth) = to_upper( it_vh[ 4 ]-text ) .
    DATA(pead) = to_upper( it_vh[ 5 ]-text ).
    DATA(card) = to_upper( it_vh[ 6 ]-text ).
    DATA(tran) = to_upper( it_vh[ 7 ]-text ).

*    SELECT * FROM zipd_surg_role_i
*    INTO TABLE @DATA(it_role_item).
*    DELETE it_role_item WHERE Cancel = 'CANCEL'.

    LOOP AT it_final ASSIGNING FIELD-SYMBOL(<wa_final>).

      LOOP AT it_role ASSIGNING FIELD-SYMBOL(<wa_role>)
      USING KEY entity
       WHERE patientid = <wa_final>-patientid AND admid = <wa_final>-admid
       AND cancel NE 'CANCEL'.

        IF <wa_role>-cancel = 'CANCEL'.
          lv_cancel = <wa_role>-fees.
        ELSE.
          IF <wa_role>-rolepl = surgent.
            lv_surg_fees = <wa_role>-fees.
          ELSEIF <wa_role>-rolepl = anth.
            lv_anesth = <wa_role>-fees.
          ELSEIF <wa_role>-rolepl = assi.
            lv_assist = <wa_role>-fees.
          ELSEIF <wa_role>-rolepl = oth.
            lv_other = <wa_role>-fees.
          ELSEIF <wa_role>-rolepl = pead.
            lv_other = <wa_role>-fees.
          ELSEIF <wa_role>-rolepl = card.
            lv_other = <wa_role>-fees.
          ELSEIF <wa_role>-rolepl = tran.
            lv_other = <wa_role>-fees.
          ENDIF.
        ENDIF.

        APPEND VALUE #(
                   surg = lv_surg_fees
                   anesth = lv_anesth
                   assist = lv_assist
                   other = lv_other
                   cancelamt = lv_cancel
                   cuky = 'INR'
                   ) TO lt_total.
        CLEAR : lv_surg_fees, lv_anesth, lv_assist, lv_other, lv_cancel.
      ENDLOOP.



      LOOP AT it_drug ASSIGNING FIELD-SYMBOL(<wa_drug>)
      USING KEY entity
       WHERE patientid = <wa_final>-patientid AND admid = <wa_final>-admid
       AND cancel NE 'CANCEL'.

        IF <wa_drug>-quan IS NOT INITIAL.
          IF <wa_drug>-cancel = 'CANCEL'.
            lv_cancel = ( <wa_drug>-rate * <wa_drug>-quan ).
          ELSE.
            lv_drug_amt = ( <wa_drug>-rate * <wa_drug>-quan ).

          ENDIF.
        ELSE.
          lv_drug_amt = 0.
        ENDIF.

        APPEND VALUE #(
                      drugamt = lv_drug_amt
                      cancelamt = lv_cancel
                      cuky = 'INR'
                      ) TO lt_total.
        CLEAR: lv_drug_amt, lv_cancel.
      ENDLOOP.

      LOOP AT it_mate ASSIGNING FIELD-SYMBOL(<wa_mat>)
      USING KEY entity
       WHERE patientid = <wa_final>-patientid AND admid = <wa_final>-admid
       AND cancel NE 'CANCEL'.

        IF <wa_mat>-rate IS NOT INITIAL.
          IF <wa_mat>-cancel = 'CANCEL'.
            lv_cancel = <wa_mat>-rate.
          ELSE.
            lv_rate = <wa_mat>-rate.
          ENDIF.
        ELSE.
          lv_rate = 0.
        ENDIF.
        APPEND VALUE #(
                    matamt = lv_rate
                    cancelamt = lv_cancel
                    cuky = 'INR'
                    ) TO lt_total.
        CLEAR: lv_rate, lv_cancel.
      ENDLOOP.

      LOOP AT lt_total ASSIGNING FIELD-SYMBOL(<ls_total>).
        wa_surg_fees      += <ls_total>-surg.
        wa_anesth         += <ls_total>-anesth.
        wa_assist         += <ls_total>-assist.
        wa_other          += <ls_total>-other.
        wa_drug_amt       += <ls_total>-drugamt.
        wa_cuky           =  'INR'.
        lv_total_amt       += <ls_total>-matamt.
        wa_cancel         += <ls_total>-cancelamt.

      ENDLOOP.
      <wa_final>-surgeon      =      wa_surg_fees .
      <wa_final>-anesthetist  =      wa_anesth    .
      <wa_final>-assistant    =      wa_assist    .
      <wa_final>-othspc       =      wa_other     .
      <wa_final>-drugamt      =      wa_drug_amt  .

      <wa_final>-netamt = <wa_final>-surgeon     +
                          <wa_final>-anesthetist +
                          <wa_final>-assistant   +
                          <wa_final>-othspc      +
                          <wa_final>-drugamt     +
                          lv_total_amt           .

      <wa_final>-cancelamt = wa_cancel.
      <wa_final>-cuky_field = 'INR'.


      MODIFY ENTITIES OF zhims_i_ipd_pobill_hd_surgery IN LOCAL MODE
      ENTITY zhims_i_ipd_probill_surg_dtls
      UPDATE FIELDS ( surgeon anesthetist assistant othspc drugamt netamt cancelamt cuky_field )
      WITH CORRESPONDING #( it_final ).

    ENDLOOP.
    CLEAR : it_final.
    CLEAR : lt_total.
  ENDMETHOD.

  METHOD set_valid_date.
    DATA: mapped_resp   TYPE RESPONSE FOR MAPPED zhims_i_ipd_pobill_hd_surgery, "response parameters
          failed_resp   TYPE RESPONSE FOR FAILED zhims_i_ipd_pobill_hd_surgery,
          reported_resp TYPE RESPONSE FOR REPORTED zhims_i_ipd_pobill_hd_surgery.

*    DATA(sys_date) = cl_abap_context_info=>get_system_date( ).
    TRY.
        DATA(time_zone) = cl_abap_context_info=>get_user_time_zone( ).
      CATCH cx_abap_context_info_error.

    ENDTRY.
    GET TIME STAMP FIELD DATA(systime).
    CONVERT TIME STAMP systime TIME ZONE time_zone INTO TIME DATA(valid_time).
    CONVERT TIME STAMP systime TIME ZONE time_zone INTO DATE DATA(sys_date).

    READ ENTITIES OF zhims_i_ipd_pobill_hd_surgery IN LOCAL MODE
 ENTITY zhims_i_ipd_probill_surg_dtls  ALL FIELDS
 WITH CORRESPONDING #( keys )
 RESULT DATA(ipdsurghd)
 FAILED DATA(ipdsurghd_read_failed).


    MODIFY ENTITIES OF zhims_i_ipd_pobill_hd_surgery IN LOCAL MODE
    ENTITY zhims_i_ipd_probill_surg_dtls
     UPDATE
     FIELDS ( sydate sytime  ) WITH
       VALUE #(  FOR ipdsurg  IN ipdsurghd (
                     %key     = ipdsurg-%key
                     %is_draft = ipdsurg-%is_draft
                     sytime   = valid_time

                  %control = VALUE #(
                     sytime    = if_abap_behv=>mk-on

                    ) ) )
       MAPPED mapped_resp
       FAILED failed_resp
       REPORTED  reported_resp.
  ENDMETHOD.

  METHOD mandatory_field.
    DATA permission_request TYPE STRUCTURE FOR PERMISSIONS REQUEST zhims_i_ipd_probill_surg_dtls.
    DATA reported_patient LIKE LINE OF reported-zhims_i_ipd_probill_surg_dtls.
    DATA(description_permission_request) = CAST cl_abap_structdescr( cl_abap_typedescr=>describe_by_data_ref( REF #( permission_request-%field ) ) ).
    DATA(components_permission_request) = description_permission_request->get_components(  ).

    LOOP AT components_permission_request INTO DATA(component_permission_request).
      permission_request-%field-(component_permission_request-name) = if_abap_behv=>mk-on.
    ENDLOOP.

    " Get current field values
    READ ENTITIES OF zhims_i_ipd_pobill_hd_surgery IN LOCAL MODE
    ENTITY zhims_i_ipd_probill_surg_dtls
    ALL FIELDS
    WITH CORRESPONDING #( keys )
    RESULT DATA(entities).

    LOOP AT entities INTO DATA(entity).

      GET PERMISSIONS ONLY INSTANCE FEATURES ENTITY zhims_i_ipd_probill_surg_dtls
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

          APPEND VALUE #( %tky = entity-%tky ) TO failed-zhims_i_ipd_probill_surg_dtls.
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

          APPEND reported_patient  TO reported-zhims_i_ipd_probill_surg_dtls.

        ENDIF.
      ENDLOOP.

    ENDLOOP.
  ENDMETHOD.

  METHOD earlynumbering_cba_surgdr.
    SELECT patientid AS patid, itemno AS item_no FROM zipd_sug_drugpdt
       FOR ALL ENTRIES IN @entities
       WHERE patientid = @entities-patientid
          INTO TABLE @DATA(lt_tab).


    DATA(lt_final_keys) = entities.

    LOOP AT lt_final_keys INTO DATA(ls_final_key) .

      SELECT MAX( item_no ) FROM @lt_tab AS itemkeys
       WHERE patid = @ls_final_key-patientid
       INTO @DATA(lv_slno1).

      LOOP AT ls_final_key-%target INTO DATA(ls_item1).

        lv_slno1 += 1.
        ls_item1-itemno = lv_slno1.
        ls_item1-patientid = ls_final_key-patientid.
        APPEND VALUE #( %cid = ls_item1-%cid %is_draft = ls_item1-%is_draft %key = ls_item1-%key )
        TO mapped-zhims_i_ipd_postbill_surg_drug.

      ENDLOOP.


    ENDLOOP.
  ENDMETHOD.

  METHOD earlynumbering_cba_surgma.
    SELECT patientid AS patid, itemno AS item_no FROM zipd_sug_matepdt
       FOR ALL ENTRIES IN @entities
       WHERE patientid = @entities-patientid
          INTO TABLE @DATA(lt_tab).


    DATA(lt_final_keys) = entities.

    LOOP AT lt_final_keys INTO DATA(ls_final_key) .

      SELECT MAX( item_no ) FROM @lt_tab AS itemkeys
       WHERE patid = @ls_final_key-patientid
       INTO @DATA(lv_slno1).

      LOOP AT ls_final_key-%target INTO DATA(ls_item1).

        lv_slno1 += 1.
        ls_item1-itemno = lv_slno1.
        ls_item1-patientid = ls_final_key-patientid.
        APPEND VALUE #( %cid = ls_item1-%cid %is_draft = ls_item1-%is_draft %key = ls_item1-%key )
        TO mapped-zhims_i_ipd_postbill_surg_mate.

      ENDLOOP.


    ENDLOOP.
  ENDMETHOD.

  METHOD earlynumbering_cba_surgro.
    SELECT patientid AS patid, itemno AS item_no FROM zipd_sug_rolepdt
       FOR ALL ENTRIES IN @entities
       WHERE patientid = @entities-patientid
          INTO TABLE @DATA(lt_tab).


    DATA(lt_final_keys) = entities.

    LOOP AT lt_final_keys INTO DATA(ls_final_key) .

      SELECT MAX( item_no ) FROM @lt_tab AS itemkeys
       WHERE patid = @ls_final_key-patientid
       INTO @DATA(lv_slno1).

      LOOP AT ls_final_key-%target INTO DATA(ls_item1).

        lv_slno1 += 1.
        ls_item1-itemno = lv_slno1.
        ls_item1-patientid = ls_final_key-patientid.
        APPEND VALUE #( %cid = ls_item1-%cid %is_draft = ls_item1-%is_draft %key = ls_item1-%key )
        TO mapped-zhims_i_ipd_postbill_surg_role.

      ENDLOOP.


    ENDLOOP.
  ENDMETHOD.

  METHOD earlynumbering_cba_surgpr.
    SELECT patientid AS patid, itemno AS item_no FROM zipd_sug_propdt
         FOR ALL ENTRIES IN @entities
       WHERE patientid = @entities-patientid
          INTO TABLE @DATA(lt_tab).


    DATA(lt_final_keys) = entities.

    LOOP AT lt_final_keys INTO DATA(ls_final_key) .

      SELECT MAX( item_no ) FROM @lt_tab AS itemkeys
       WHERE patid = @ls_final_key-patientid
       INTO @DATA(lv_slno1).

      LOOP AT ls_final_key-%target INTO DATA(ls_item1).

        lv_slno1 += 1.
        ls_item1-itemno = lv_slno1.
        ls_item1-patientid = ls_final_key-patientid.
        APPEND VALUE #( %cid = ls_item1-%cid %is_draft = ls_item1-%is_draft %key = ls_item1-%key )
        TO mapped-zhims_i_ipd_postbill_surg_pro.

      ENDLOOP.


    ENDLOOP.
  ENDMETHOD.

  METHOD get_instance_features.
    TRY.
        DATA(lv_user_bp) = cl_abap_context_info=>get_user_business_partner_id( ).
      CATCH cx_abap_context_info_error.
        "handle exception
    ENDTRY.
    SELECT SINGLE * FROM zauth_admin_tab
    WHERE appname = 'IPDSURGERY'
    AND userid = @lv_user_bp
    INTO @DATA(ls_auth).

    READ ENTITIES OF zhims_i_ipd_pobill_hd_surgery IN LOCAL MODE
        ENTITY zhims_i_ipd_probill_surg_dtls ALL FIELDS WITH
        CORRESPONDING #( keys ) RESULT DATA(lt_surg_hrd).
*    IF lt_surg_hrd IS NOT INITIAL.
*      DATA(ls_hdr) = lt_surg_hrd[ 1 ].
    LOOP AT lt_surg_hrd INTO DATA(ls_hdr).
*      SELECT SINGLE * FROM zipd_discharge
*      WHERE zpatientid = @ls_hdr-patientid
*      AND zadmissionid = @ls_hdr-admid
*      INTO @DATA(ls_discharge).

      SELECT SINGLE * FROM zipd_surg_hdr WHERE
       admid = @ls_hdr-admid
      AND patientid = @ls_hdr-patientid
      AND sydate = @ls_hdr-sydate
      INTO @DATA(surgerydb).

      APPEND VALUE #(
    %tky = ls_hdr-%tky


   %update = COND #(  WHEN (    ls_auth-updateflag = abap_true )
                                   OR surgerydb IS INITIAL
                                   THEN if_abap_behv=>fc-o-enabled
                                   ELSE if_abap_behv=>fc-o-disabled )
   %delete = COND #(  WHEN (    ls_auth-deleteflag = abap_true )
                                   OR surgerydb IS INITIAL
                                   THEN if_abap_behv=>fc-o-enabled
                                   ELSE if_abap_behv=>fc-o-disabled )
    ) TO result.
    ENDLOOP.
  ENDMETHOD.

ENDCLASS.

CLASS lhc_zhims_i_ipd_pobill_hd_surg DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.

    METHODS get_instance_authorizations FOR INSTANCE AUTHORIZATION
      IMPORTING keys REQUEST requested_authorizations FOR zhims_i_ipd_pobill_hd_surgery RESULT result.

    METHODS get_global_authorizations FOR GLOBAL AUTHORIZATION
      IMPORTING REQUEST requested_authorizations FOR zhims_i_ipd_pobill_hd_surgery RESULT result.
    METHODS fetch_patientdata FOR DETERMINE ON MODIFY
      IMPORTING keys FOR zhims_i_ipd_pobill_hd_surgery~fetch_patientdata.
    METHODS get_instance_features FOR INSTANCE FEATURES
      IMPORTING keys REQUEST requested_features FOR zhims_i_ipd_pobill_hd_surgery RESULT result.
    METHODS precheck_cba_surgery FOR PRECHECK
      IMPORTING entities FOR CREATE zhims_i_ipd_pobill_hd_surgery\_surgery.


ENDCLASS.

CLASS lhc_zhims_i_ipd_pobill_hd_surg IMPLEMENTATION.

  METHOD get_instance_authorizations.
  ENDMETHOD.

  METHOD get_global_authorizations.
  ENDMETHOD.


  METHOD fetch_patientdata.
    READ ENTITY IN LOCAL MODE
      zhims_i_ipd_pobill_hd_surgery ALL FIELDS WITH
     CORRESPONDING #( keys )
     RESULT DATA(lt_postbill)  .

    DATA(lvpat_id) = lt_postbill[ 1 ]-patient_id.
    DATA(lvadm_id) =  lt_postbill[ 1 ]-adm_id.

    SELECT SINGLE * FROM zipd_fbill_hdr
    WHERE adm_id = @lvadm_id AND patient_id = @lvpat_id
    INTO @DATA(ls_fbilhdr_dtl).
    LOOP AT lt_postbill INTO DATA(ls_item).
      MODIFY ENTITIES OF zhims_i_ipd_pobill_hd_surgery IN LOCAL MODE
        ENTITY zhims_i_ipd_pobill_hd_surgery
        UPDATE FIELDS ( either ipd_bill patname zdate  ztime  status tparefno statcount secamt gross_amount
                           befr_gross_amount  package_amount excess_amount service_charge disc_per zdisc_amt
                           znet_amt amount afterd_net_amount annex_gross_amount annex_service_charge annex_znet_amt
                           inadd_items non_sec_amt co_payment_amt approved gstin_no
                           cuky                   )
      WITH VALUE #( (
                         %key                   = ls_item-%key
                         %is_draft              = ls_item-%is_draft
                         either                 =  ls_fbilhdr_dtl-either
                         ipd_bill               =  ls_fbilhdr_dtl-ipd_bill
                         patname                =  ls_fbilhdr_dtl-patname
                         zdate                  =  ls_fbilhdr_dtl-zdate
                         ztime                  =  ls_fbilhdr_dtl-ztime
                         status                 =  ls_fbilhdr_dtl-status
                         tparefno               =  ls_fbilhdr_dtl-tparefno
                         statcount              =  ls_fbilhdr_dtl-statcount
                         secamt                 =  ls_fbilhdr_dtl-secamt
                         gross_amount           =  ls_fbilhdr_dtl-gross_amount
                         befr_gross_amount      =  ls_fbilhdr_dtl-befr_gross_amount
                         package_amount         =  ls_fbilhdr_dtl-package_amount
                         excess_amount          =  ls_fbilhdr_dtl-excess_amount
                         service_charge         =  ls_fbilhdr_dtl-service_charge
                         disc_per               =  ls_fbilhdr_dtl-disc_per
                         zdisc_amt              =  ls_fbilhdr_dtl-zdisc_amt
                         znet_amt               =  ls_fbilhdr_dtl-znet_amt
                         amount                 =  ls_fbilhdr_dtl-amount
                         afterd_net_amount      =  ls_fbilhdr_dtl-afterd_net_amount
                         annex_gross_amount     =  ls_fbilhdr_dtl-annex_gross_amount
                         annex_service_charge   =  ls_fbilhdr_dtl-annex_service_charge
                         annex_znet_amt         =  ls_fbilhdr_dtl-annex_znet_amt
                         inadd_items            =  ls_fbilhdr_dtl-inadd_items
                         non_sec_amt            =  ls_fbilhdr_dtl-non_sec_amt
                         co_payment_amt         =  ls_fbilhdr_dtl-co_payment_amt
                         approved               =  ls_fbilhdr_dtl-approved
                         gstin_no               =  ls_fbilhdr_dtl-gstin_no
                         cuky                   =  ls_fbilhdr_dtl-cuky
                      %control = VALUE #(
                      either                    =  if_abap_behv=>mk-on
                      ipd_bill                  =  if_abap_behv=>mk-on
                      patname                   =  if_abap_behv=>mk-on
                      zdate                     =  if_abap_behv=>mk-on
                      ztime                     =  if_abap_behv=>mk-on
                      status                    =  if_abap_behv=>mk-on
                      tparefno                  =  if_abap_behv=>mk-on
                      statcount                 =  if_abap_behv=>mk-on
                      secamt                    =  if_abap_behv=>mk-on
                      gross_amount              =  if_abap_behv=>mk-on
                      befr_gross_amount         =  if_abap_behv=>mk-on
                      package_amount            =  if_abap_behv=>mk-on
                      excess_amount             =  if_abap_behv=>mk-on
                      service_charge            =  if_abap_behv=>mk-on
                      disc_per                  =  if_abap_behv=>mk-on
                      zdisc_amt                 =  if_abap_behv=>mk-on
                      znet_amt                  =  if_abap_behv=>mk-on
                      amount                    =  if_abap_behv=>mk-on
                      afterd_net_amount         =  if_abap_behv=>mk-on
                      annex_gross_amount        =  if_abap_behv=>mk-on
                      annex_service_charge      =  if_abap_behv=>mk-on
                      annex_znet_amt            =  if_abap_behv=>mk-on
                      inadd_items               =  if_abap_behv=>mk-on
                      non_sec_amt               =  if_abap_behv=>mk-on
                      co_payment_amt            =  if_abap_behv=>mk-on
                      approved                  =  if_abap_behv=>mk-on
                      gstin_no                  =  if_abap_behv=>mk-on
                      cuky                      =  if_abap_behv=>mk-on


                ) ) ) .

    ENDLOOP.
  ENDMETHOD.

  METHOD get_instance_features.
    TRY.
        DATA(lv_user_bp) = cl_abap_context_info=>get_user_business_partner_id( ).
      CATCH cx_abap_context_info_error.
        "handle exception
    ENDTRY.
    SELECT SINGLE * FROM zauth_admin_tab
    WHERE appname = 'IPDPOBILL'
    AND userid = @lv_user_bp
    INTO @DATA(ls_auth).

    SELECT SINGLE * FROM zauth_admin_tab
        WHERE appname = 'IPDSURGERY'
        AND userid = @lv_user_bp
        INTO @DATA(ls_auth_surg).

    SELECT FROM yvh_ipd_rcpt_paytype FIELDS value_position, text  INTO TABLE @DATA(lt_payment_type).
    SORT: lt_payment_type BY value_position.
    DATA(lv_adv)    =  lt_payment_type[ 1 ]-text .
    DATA(lv_final)  =  lt_payment_type[ 2 ]-text .
    DATA(lv_befadv) =  lt_payment_type[ 3 ]-text .

    READ ENTITIES OF zhims_i_ipd_pobill_hd_surgery IN LOCAL MODE
        ENTITY zhims_i_ipd_pobill_hd_surgery ALL FIELDS
        WITH CORRESPONDING #( keys )
        RESULT DATA(lt_pobill).
    LOOP AT lt_pobill INTO DATA(ls_pobill).
      SELECT SINGLE * FROM zyipd_postbil_hd WHERE patient_id  = @ls_pobill-patient_id
            AND adm_id = @ls_pobill-adm_id
            INTO @DATA(pobilldb).

      APPEND VALUE #(

        %tky = ls_pobill-%tky


        %action-edit  = COND #( WHEN ls_auth-updateflag = abap_true
                                   OR pobilldb IS INITIAL
                                   THEN if_abap_behv=>fc-o-enabled
                                   ELSE if_abap_behv=>fc-o-disabled )
        %update = COND #(  WHEN  ls_auth-updateflag = abap_true
                                   OR pobilldb IS INITIAL
                                   THEN if_abap_behv=>fc-o-enabled
                                   ELSE if_abap_behv=>fc-o-disabled )
        %delete = COND #(  WHEN  ls_auth-deleteflag = abap_true
                                   OR pobilldb IS INITIAL
                                   THEN if_abap_behv=>fc-o-enabled
                                   ELSE if_abap_behv=>fc-o-disabled )

       %assoc-_surgery = COND   #(  WHEN  ls_auth_surg-createflag = abap_true
                                   THEN if_abap_behv=>fc-o-enabled
                                   ELSE if_abap_behv=>fc-o-disabled )

                  ) TO result.
    ENDLOOP.
  ENDMETHOD.

  METHOD precheck_cba_surgery.
    READ ENTITIES OF zhims_i_ipd_pobill_hd_surgery IN LOCAL MODE
          ENTITY zhims_i_ipd_pobill_hd_surgery
          FIELDS ( adm_id )
          WITH CORRESPONDING #( entities )
          RESULT DATA(lt_headers).

    LOOP AT entities ASSIGNING FIELD-SYMBOL(<ls_parent_entity>).
      READ TABLE lt_headers INDEX 1 INTO DATA(ls_header_db).
      SELECT SINGLE zeffectdt
        FROM zipd_discharge
        WHERE zadmissionid = @ls_header_db-adm_id
        INTO @DATA(lv_discharge_date).

      IF lv_discharge_date IS NOT INITIAL.

        LOOP AT <ls_parent_entity>-%target ASSIGNING FIELD-SYMBOL(<ls_new_surgery>).

          IF <ls_new_surgery>-sydate > lv_discharge_date.

            APPEND VALUE #(
              %tky = <ls_parent_entity>-%tky  " The Parent Key
              %cid = <ls_new_surgery>-%cid    " The Content ID of the specific new child line
            ) TO failed-zhims_i_ipd_pobill_hd_surgery.

            APPEND VALUE #(
              %tky = <ls_parent_entity>-%tky
              %cid = <ls_new_surgery>-%cid
              %msg = new_message_with_text(
                       severity = if_abap_behv_message=>severity-error
                       text     = |Surgery cannot be after Discharge{ lv_discharge_date DATE = USER }.|
                     )
            ) TO reported-zhims_i_ipd_pobill_hd_surgery.

          ENDIF.
        ENDLOOP.
      ENDIF.
    ENDLOOP.
  ENDMETHOD.

ENDCLASS.
