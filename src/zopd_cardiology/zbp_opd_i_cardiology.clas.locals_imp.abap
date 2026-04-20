CLASS lhc_zopd_i_cardio_medicine DEFINITION INHERITING FROM cl_abap_behavior_handler.

  PRIVATE SECTION.

    METHODS mandatory_field_check FOR VALIDATE ON SAVE
      IMPORTING keys FOR zopd_i_cardio_medicine~mandatory_field_check.

ENDCLASS.

CLASS lhc_zopd_i_cardio_medicine IMPLEMENTATION.

  METHOD mandatory_field_check.
    DATA permission_request TYPE STRUCTURE FOR PERMISSIONS REQUEST zopd_i_cardio_medicine.
    DATA reported_patient LIKE LINE OF reported-zopd_i_cardio_medicine.
    DATA(description_permission_request) = CAST cl_abap_structdescr( cl_abap_typedescr=>describe_by_data_ref( REF #( permission_request-%field ) ) ).
    DATA(components_permission_request) = description_permission_request->get_components(  ).

    LOOP AT components_permission_request INTO DATA(component_permission_request).
      permission_request-%field-(component_permission_request-name) = if_abap_behv=>mk-on.
    ENDLOOP.

    " Get current field values
    READ ENTITIES OF zopd_i_cardiology IN LOCAL MODE
    ENTITY zopd_i_cardio_medicine
      ALL FIELDS
      WITH CORRESPONDING #( keys )
      RESULT DATA(entities).

    LOOP AT entities INTO DATA(entity).

      GET PERMISSIONS ONLY INSTANCE FEATURES ENTITY zopd_i_cardio_medicine
                FROM VALUE #( ( %key = entity-%key  ) )
                REQUEST permission_request
                RESULT DATA(permission_result)
                FAILED DATA(failed_permission_result)
                REPORTED DATA(reported_permission_result).

      LOOP AT components_permission_request INTO component_permission_request.

        "permission result for instances (field ( features : instance ) MandFieldInstfeat;) is stored in an internal table.
        "So we have to retrieve the information for the current entity
        "whereas the global information (field ( mandatory ) MandFieldBdef;) is stored in a structure

        IF ( permission_result-instances[ KEY entity opdbill = entity-opdbill zuuid = entity-zuuid slno = entity-slno   ]-%field-(component_permission_request-name) = if_abap_behv=>fc-f-mandatory OR
             permission_result-global-%field-(component_permission_request-name) = if_abap_behv=>fc-f-mandatory ) AND
             entity-(component_permission_request-name) IS INITIAL.

          APPEND VALUE #( %tky = entity-%tky ) TO failed-zopd_i_cardio_medicine.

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

          APPEND reported_patient  TO reported-zopd_i_cardio_medicine.

        ENDIF.
      ENDLOOP.

    ENDLOOP.
  ENDMETHOD.

ENDCLASS.

CLASS lhc_zopd_i_cardiology DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.

    METHODS get_instance_authorizations FOR INSTANCE AUTHORIZATION
      IMPORTING keys REQUEST requested_authorizations FOR zopd_i_cardiology RESULT result.
    METHODS get_instance_features FOR INSTANCE FEATURES
      IMPORTING keys REQUEST requested_features FOR zopd_i_cardiology RESULT result.
    METHODS cardio FOR MODIFY
      IMPORTING keys FOR ACTION zopd_i_cardiology~cardio RESULT result.
    METHODS setpredefined_data FOR DETERMINE ON MODIFY
      IMPORTING keys FOR zopd_i_cardiology~setpredefined_data.
    METHODS get_global_authorizations FOR GLOBAL AUTHORIZATION
      IMPORTING REQUEST requested_authorizations FOR zopd_i_cardiology RESULT result.
    METHODS get_data FOR DETERMINE ON MODIFY
      IMPORTING keys FOR zopd_i_cardiology~get_data.
    METHODS mandatory_field_check FOR VALIDATE ON SAVE
      IMPORTING keys FOR zopd_i_cardiology~mandatory_field_check.
    METHODS earlynumbering_cba_parent FOR NUMBERING
      IMPORTING entities FOR CREATE zopd_i_cardiology\_parent.

    METHODS:
      __json2abap
        IMPORTING
          ir_input_data TYPE data
        CHANGING
          cr_abap_data  TYPE data.


ENDCLASS.

CLASS lhc_zopd_i_cardiology IMPLEMENTATION.

  METHOD get_instance_authorizations.
  ENDMETHOD.

  METHOD get_instance_features.

    READ ENTITIES OF zopd_i_cardiology IN LOCAL MODE
  ENTITY zopd_i_cardiology
  ALL  FIELDS
  WITH CORRESPONDING #( keys )
  RESULT DATA(lt_cardiology).

    LOOP AT lt_cardiology ASSIGNING FIELD-SYMBOL(<fs_cardiology>).
      APPEND VALUE #( %tky = <fs_cardiology>-%tky

              %field-zpainscore = COND #( WHEN <fs_cardiology>-zpainscrn = 'YES'
                                   THEN if_abap_behv=>fc-f-mandatory
                                   ELSE if_abap_behv=>fc-f-read_only )
              %field-ztreatextmlen = COND #( WHEN <fs_cardiology>-ztreathosp = 'YES'
                                   THEN if_abap_behv=>fc-f-mandatory
                                   ELSE if_abap_behv=>fc-f-read_only )
              %field-patientname = COND #( WHEN <fs_cardiology>-patientname IS NOT INITIAL
                                   THEN if_abap_behv=>fc-f-read_only
                                   ELSE if_abap_behv=>fc-f-mandatory )
              %field-zpatientid = COND #( WHEN <fs_cardiology>-zpatientid IS NOT INITIAL
                                   THEN if_abap_behv=>fc-f-read_only
                                   ELSE if_abap_behv=>fc-f-mandatory )
              %field-gender = COND #( WHEN <fs_cardiology>-gender IS NOT INITIAL
                                   THEN if_abap_behv=>fc-f-read_only
                                   ELSE if_abap_behv=>fc-f-mandatory )
              %field-zage = COND #( WHEN <fs_cardiology>-zage IS NOT INITIAL
                                   THEN if_abap_behv=>fc-f-read_only
                                   ELSE if_abap_behv=>fc-f-mandatory )
              %field-zageunit = COND #( WHEN <fs_cardiology>-zageunit IS NOT INITIAL
                                   THEN if_abap_behv=>fc-f-read_only
                                   ELSE if_abap_behv=>fc-f-mandatory )
              %field-payername = COND #( WHEN <fs_cardiology>-payername IS NOT INITIAL
                                   THEN if_abap_behv=>fc-f-read_only
                                   ELSE if_abap_behv=>fc-f-mandatory )
             %field-zbilldate = COND #( WHEN <fs_cardiology>-zbilldate IS NOT INITIAL
                                   THEN if_abap_behv=>fc-f-read_only
                                   ELSE if_abap_behv=>fc-f-mandatory )
             %field-doctorname = COND #( WHEN <fs_cardiology>-doctorname IS NOT INITIAL
                                   THEN if_abap_behv=>fc-f-read_only
                                   ELSE if_abap_behv=>fc-f-mandatory )

       ) TO result.

    ENDLOOP.


    TRY.
        DATA(lv_user_bp) = cl_abap_context_info=>get_user_business_partner_id( ).
      CATCH cx_abap_context_info_error.
        "handle exception
    ENDTRY.

    SELECT SINGLE * FROM zauth_admin_tab
    WHERE appname = 'CARD'
    AND userid = @lv_user_bp
    INTO @DATA(ls_auth_seritem).

    READ ENTITIES OF zopd_i_cardiology IN LOCAL MODE
    ENTITY zopd_i_cardiology ALL FIELDS WITH
    CORRESPONDING #( keys ) RESULT DATA(lt_card).
    LOOP AT  lt_card INTO DATA(ls_card).

      APPEND VALUE #(
    %tky = ls_card-%tky



   %action-edit  = COND #( WHEN ls_auth_seritem-updateflag IS NOT INITIAL
                                   THEN if_abap_behv=>fc-o-enabled
                                   ELSE if_abap_behv=>fc-o-disabled )
    %action-cardio  = COND #( WHEN ls_card-%is_draft = if_abap_behv=>mk-off OR ls_auth_seritem-readflag IS NOT INITIAL
                                   THEN if_abap_behv=>fc-o-enabled
                                   ELSE if_abap_behv=>fc-o-disabled )
   %update = COND #(  WHEN ls_auth_seritem-updateflag IS NOT INITIAL
                                   THEN if_abap_behv=>fc-o-enabled
                                   ELSE if_abap_behv=>fc-o-disabled )
   %delete = COND #(  WHEN ls_auth_seritem-deleteflag IS NOT INITIAL
                                   THEN if_abap_behv=>fc-o-enabled
                                   ELSE if_abap_behv=>fc-o-disabled )
    ) TO result.

    ENDLOOP.

  ENDMETHOD.


  METHOD cardio.

**********************************************************************
    TYPES :
      BEGIN OF ty_schema_body,
        xsd_schema  TYPE xstring,
        schema_name TYPE c LENGTH 30,
        note        TYPE c LENGTH 280,
      END OF ty_schema_body,
      BEGIN OF ty_schema_body_in,
        xsd_schema  TYPE string,
        schema_name TYPE c LENGTH 30,
        note        TYPE c LENGTH 280,
      END OF ty_schema_body_in,
      BEGIN OF ty_template_body,
        xdp_template        TYPE xstring,
        template_name       TYPE c LENGTH 30,
        description         TYPE c LENGTH 280,
        note                TYPE c LENGTH 280,
        locale              TYPE c LENGTH 6,
        language            TYPE c LENGTH 280,
        master_language     TYPE c LENGTH 280,
        business_area       TYPE c LENGTH 280,
        business_department TYPE c LENGTH 280,
      END OF ty_template_body,
      BEGIN OF ty_template_body_in,
        xdp_template        TYPE string,
        template_name       TYPE c LENGTH 30,
        description         TYPE c LENGTH 280,
        note                TYPE c LENGTH 280,
        locale              TYPE c LENGTH 6,
        language            TYPE c LENGTH 280,
        master_language     TYPE c LENGTH 280,
        business_area       TYPE c LENGTH 280,
        business_department TYPE c LENGTH 280,
      END OF ty_template_body_in,
      tt_templates TYPE STANDARD TABLE OF ty_template_body WITH KEY template_name,
      BEGIN OF ty_form_body,
        form_name   TYPE c LENGTH 30,
        description TYPE c LENGTH 280,
        note        TYPE c LENGTH 30,
      END OF ty_form_body,
      tt_forms TYPE STANDARD TABLE OF ty_form_body WITH KEY form_name,
      BEGIN OF ty_version_history,
        version_object_id      TYPE string,
        version_number         TYPE string,
        is_latest_version      TYPE abap_boolean,
        last_modification_date TYPE string,
      END OF ty_version_history,
      tt_versions TYPE STANDARD TABLE OF ty_version_history WITH KEY version_object_id.

    DATA http_header_fields  TYPE if_web_http_request=>name_value_pairs  .

    DATA: rs_form TYPE ty_form_body.
    DATA: rs_form_rcpt TYPE ty_form_body.
    DATA: rs_template TYPE ty_template_body.
    DATA: rs_template_rcpt TYPE ty_template_body.
**********************************************************************
    TYPES: BEGIN OF ty_poh,
             poh_nrm   TYPE c LENGTH 3,
             poh_abnrm TYPE c LENGTH 3,
           END OF ty_poh.
    TYPES: BEGIN OF ty_aoh,
             aoh_nrm   TYPE c LENGTH 3,
             aoh_abnrm TYPE c LENGTH 3,
           END OF ty_aoh.

    TYPES: BEGIN OF ty_mobp,
             mobp_nrm   TYPE c LENGTH 3,
             mobp_abnrm TYPE c LENGTH 3,
           END OF ty_mobp.

    TYPES: BEGIN OF ty_ca,
             ca_nrm   TYPE c LENGTH 3,
             ca_abnrm TYPE c LENGTH 3,
           END OF ty_ca.

    TYPES: BEGIN OF ty_aba,
             aa_nrm   TYPE c LENGTH 3,
             aa_abnrm TYPE c LENGTH 3,
           END OF ty_aba.

    TYPES: BEGIN OF ty_fa,
             fa_nrm   TYPE c LENGTH 3,
             fa_abnrm TYPE c LENGTH 3,
           END OF ty_fa.

    TYPES: BEGIN OF ty_pp,
             pp_nrm   TYPE c LENGTH 3,
             pp_abnrm TYPE c LENGTH 3,
           END OF ty_pp.

    TYPES: BEGIN OF ty_eop,
             eopeav_nrm   TYPE c LENGTH 3,
             eopeav_abnrm TYPE c LENGTH 3,
           END OF ty_eop.
    TYPES: BEGIN OF ty_card_abnrm,
             card_abnrmfnd TYPE c LENGTH 500,
           END OF ty_card_abnrm.
    TYPES: BEGIN OF ty_aore,
             aore_nrm   TYPE c LENGTH 3,
             aore_abnrm TYPE c LENGTH 3,
           END OF ty_aore.

    TYPES: BEGIN OF ty_aol,
             aol_nrm   TYPE c LENGTH 3,
             aol_abnrm TYPE c LENGTH 3,
           END OF ty_aol.
    TYPES: BEGIN OF ty_resp_abnrm,
             resp_abnrmfnd TYPE c LENGTH 500,
           END OF ty_resp_abnrm.

    TYPES: BEGIN OF ty_medicine,
             medicine_name TYPE string,
             route         TYPE c LENGTH 15,
             dosage        TYPE c LENGTH 20,
             value         TYPE c LENGTH 3,
             duration      TYPE c LENGTH 10,
             when          TYPE c LENGTH 20,
           END OF ty_medicine.
    TYPES : BEGIN OF ty_note,
              notetxt   TYPE c LENGTH 20,
              notevalue TYPE c LENGTH 1000,
            END OF ty_note.
    DATA: wa_note TYPE ty_note,
          it_note TYPE TABLE OF ty_note.
    DATA: it_poh        TYPE STANDARD TABLE OF ty_poh,
          wa_poh        TYPE ty_poh,
          it_aoh        TYPE STANDARD TABLE OF ty_aoh,
          wa_aoh        TYPE ty_aoh,
          it_mobp       TYPE STANDARD TABLE OF ty_mobp,
          wa_mobp       TYPE ty_mobp,
          it_ca         TYPE STANDARD TABLE OF ty_ca,
          wa_ca         TYPE ty_ca,
          it_aba        TYPE STANDARD TABLE OF ty_aba,
          wa_aba        TYPE ty_aba,
          it_fa         TYPE STANDARD TABLE OF ty_fa,
          wa_fa         TYPE ty_fa,
          it_pp         TYPE STANDARD TABLE OF ty_pp,
          wa_pp         TYPE ty_pp,
          it_eop        TYPE STANDARD TABLE OF ty_eop,
          wa_eop        TYPE ty_eop,
          it_card_abnrm TYPE STANDARD TABLE OF ty_card_abnrm,
          wa_card_abnrm TYPE ty_card_abnrm,
          it_aore       TYPE STANDARD TABLE OF ty_aore,
          wa_aore       TYPE ty_aore,
          it_aol        TYPE STANDARD TABLE OF ty_aol,
          wa_aol        TYPE ty_aol,
          it_resp_abnrm TYPE STANDARD TABLE OF ty_resp_abnrm,
          wa_resp_abnrm TYPE ty_resp_abnrm,
          it_medicine   TYPE STANDARD TABLE OF ty_medicine,
          wa_medicine   TYPE ty_medicine.

    TYPES: BEGIN OF ty_cardio,
             opd_bill          TYPE zopd_no,
             patname           TYPE string,
             uhid              TYPE zpatient_id,
             gender            TYPE zgender,
             pat_age           TYPE c LENGTH 30,
             payername         TYPE c LENGTH 100,
             doc_name          TYPE zext_doctor,
             bill_date         TYPE datum,
             vist_date         TYPE datum,
             chief_comp        TYPE c LENGTH 1000,
             his_prest_illness TYPE c LENGTH 1000,
             allergy           TYPE c LENGTH 1000,
             nopain            TYPE  c LENGTH 1,
             pain              TYPE c LENGTH 1,
             pain_score        TYPE zpain_score,
             pmd_no            TYPE c LENGTH 1,
             pmd_yes           TYPE c LENGTH 1,
             past_medi         TYPE c LENGTH 1000,
             family_hist       TYPE c LENGTH 1000,
             social_hist       TYPE c LENGTH 1000,
             current_medi      TYPE c LENGTH 1000,
             sitting_blood     TYPE zphy_sbp,
             supine_blood      TYPE zphy_sbp,
             pulse_rate        TYPE zphy_sbp,
             respiration       TYPE  zphy_sbp,
             temperature       TYPE zphy_sbp,
             height            TYPE zphy_sbp,
             weight            TYPE zphy_sbp,
             development       TYPE zgap_deve,
             nutrition         TYPE zgap_deve,
             others            TYPE zgap_deve,
*             cardio_abnrm      TYPE zcard_abnrm_fnd,
*             resp_abnrm        TYPE zcard_abnrm_fnd,
             osef              TYPE c LENGTH 1000,
             pdfd              TYPE c LENGTH 1000,
             inv_plan          TYPE c LENGTH 1000,
*             medi_adv          TYPE ztreat_mlt,
             hr_yes            TYPE c LENGTH 1,
             hr_no             TYPE c LENGTH 1,
             elos              TYPE  c LENGTH 1000,
             remarks           TYPE  c LENGTH 1000,
             ifother           TYPE  c LENGTH 1000,
             flw_date          TYPE  datum,
             doctor_name       TYPE c LENGTH 120,
             degree            TYPE c LENGTH 120,
             registration      TYPE c LENGTH 120,
             signature         TYPE zattach,
             curr_date         TYPE datum,
             curr_time         TYPE uzeit,
             poh               TYPE STANDARD TABLE OF ty_poh WITH NON-UNIQUE DEFAULT KEY,
             aoh               TYPE STANDARD TABLE OF ty_aoh WITH NON-UNIQUE DEFAULT KEY,
             mobp              TYPE STANDARD TABLE OF ty_mobp WITH NON-UNIQUE DEFAULT KEY,
             ca                TYPE STANDARD TABLE OF ty_ca WITH NON-UNIQUE DEFAULT KEY,
             aba               TYPE STANDARD TABLE OF ty_aba WITH NON-UNIQUE DEFAULT KEY,
             fa                TYPE STANDARD TABLE OF ty_fa WITH NON-UNIQUE DEFAULT KEY,
             pp                TYPE STANDARD TABLE OF ty_pp WITH NON-UNIQUE DEFAULT KEY,
             eop               TYPE STANDARD TABLE OF ty_eop WITH NON-UNIQUE DEFAULT KEY,
             card_abnrm        TYPE STANDARD TABLE OF ty_card_abnrm WITH NON-UNIQUE DEFAULT KEY,
             aore              TYPE STANDARD TABLE OF ty_aore WITH NON-UNIQUE DEFAULT KEY,
             aol               TYPE STANDARD TABLE OF ty_aol WITH NON-UNIQUE DEFAULT KEY,
             resp_abnrm        TYPE STANDARD TABLE OF ty_resp_abnrm WITH NON-UNIQUE DEFAULT KEY,
             medicine          TYPE STANDARD TABLE OF ty_medicine WITH NON-UNIQUE DEFAULT KEY,
             note              TYPE STANDARD TABLE OF ty_note WITH NON-UNIQUE DEFAULT KEY,
           END OF ty_cardio.

    DATA: wa_final TYPE ty_cardio.

    DATA(sys_date) = cl_abap_context_info=>get_system_date( ).
    TRY.
        DATA(time_zone) = cl_abap_context_info=>get_user_time_zone( ).
      CATCH cx_abap_context_info_error.
        "handle exception
    ENDTRY.
    GET TIME STAMP FIELD DATA(systime).
    CONVERT TIME STAMP systime TIME ZONE time_zone INTO TIME DATA(systime_local).


    READ ENTITIES OF zopd_i_cardiology IN LOCAL MODE
    ENTITY zopd_i_cardiology
    ALL FIELDS
    WITH CORRESPONDING #(  keys )
    RESULT DATA(lt_cardiology_pdf).

    READ ENTITIES OF zopd_i_cardiology IN LOCAL MODE
    ENTITY zopd_i_cardiology BY \_parent
    ALL FIELDS
    WITH CORRESPONDING #( keys )
    RESULT DATA(it_med_pdf).

    LOOP AT lt_cardiology_pdf INTO DATA(wa_cardiology).

      SELECT SINGLE * FROM zcardiology WHERE zuuid EQ @wa_cardiology-zuuid INTO @DATA(temp_card).
      IF sy-subrc EQ 0.

        wa_final-opd_bill  = wa_cardiology-opdbill.
        wa_final-uhid      = wa_cardiology-zpatientid.
*        wa_final-patname   = wa_cardiology-patientname.
        wa_final-gender    = wa_cardiology-gender.
        wa_final-payername = wa_cardiology-payername.

        SELECT SINGLE * FROM zclinic_book WHERE opd_id EQ @wa_cardiology-opdbill INTO @DATA(ls_opd_it).
        SELECT SINGLE * FROM zopd_bill WHERE opd_bill EQ @wa_cardiology-opdbill INTO @DATA(ls_opd_hd).
        wa_final-doc_name = ls_opd_it-docname.
        wa_final-bill_date = ls_opd_hd-zdate.
        wa_final-vist_date = ls_opd_it-book_date.

        SELECT SINGLE * FROM zpatient_reg WHERE customerid = @wa_cardiology-zpatientid INTO @DATA(wa_patient).

        DATA: e_months TYPE i,
              e_days   TYPE i,
              e_years  TYPE i,
              e_year   TYPE string,
              e_month  TYPE string,
              e_day    TYPE string.


        DATA(obj_class) = NEW zdate_to_age(  ).

        obj_class->date_to_age( EXPORTING i_from_date = wa_patient-zdob i_to_date = sys_date IMPORTING e_age_years = e_years e_age_months = e_months e_age_days = e_days ).


        e_year = e_years.
        e_month = e_months.
        e_day = e_days.

        IF wa_patient-zdob IS INITIAL.
          SHIFT wa_patient-zage LEFT DELETING LEADING '0'.
          CONCATENATE wa_patient-zage wa_patient-zage_unit INTO wa_final-pat_age SEPARATED BY space.
        ELSE.

          IF e_year IS INITIAL OR e_month IS INITIAL.
            CONCATENATE e_day 'Days' INTO wa_final-pat_age SEPARATED BY space.
          ELSEIF e_year IS INITIAL.
            CONCATENATE e_month 'Months' e_day 'Days' INTO wa_final-pat_age SEPARATED BY space.
          ELSE.
            CONCATENATE e_year 'Years' e_month 'Months' e_day 'Days' INTO wa_final-pat_age SEPARATED BY space.

          ENDIF.

        ENDIF.

        CONCATENATE wa_patient-ztitle wa_patient-zfname wa_patient-zmname wa_patient-zlname INTO wa_final-patname SEPARATED BY space.
        wa_final-chief_comp = wa_cardiology-zchiefcomp.
        wa_final-his_prest_illness = wa_cardiology-zhistprstill.

        IF wa_cardiology-zpainscrn EQ 'YES'.
          wa_final-nopain = '0'.
          wa_final-pain = '1'.
        ELSEIF wa_cardiology-zpainscrn EQ 'NO'.
          wa_final-nopain = '1'.
          wa_final-pain = '0'.
        ENDIF.

        wa_final-pain_score = wa_cardiology-zpainscore.

        IF wa_cardiology-zpainmngt EQ 'YES'.
          wa_final-pmd_yes = '1'.
          wa_final-pmd_no = '0'.
        ELSEIF wa_cardiology-zpainmngt EQ 'NO'.
          wa_final-pmd_yes = '0'.
          wa_final-pmd_no = '1'.
        ENDIF.

        wa_final-past_medi = wa_cardiology-zpastmedhist.
        wa_final-family_hist = wa_cardiology-zfamilyhist.
        wa_final-social_hist = wa_cardiology-zsocialhist.
        wa_final-current_medi = wa_cardiology-zcurrmedi.
        wa_final-sitting_blood = wa_cardiology-zphysbp.
        wa_final-supine_blood = wa_cardiology-zphysubp.
        wa_final-pulse_rate = wa_cardiology-zphyprr.
        wa_final-respiration = wa_cardiology-zphyres.
        wa_final-temperature = wa_cardiology-zphytemp.
        wa_final-height = wa_cardiology-zphyht.
        wa_final-weight = wa_cardiology-zphywt.
        wa_final-development = wa_cardiology-zgapdeve.
        wa_final-nutrition = wa_cardiology-zgapnutri.
        wa_final-others = wa_cardiology-zgapothers.
*        wa_final-resp_abnrm = wa_cardiology-zrespabnrmfnd.
        wa_card_abnrm-card_abnrmfnd = wa_cardiology-zcardabnrmfnd.
        wa_final-osef = wa_cardiology-zosef.
        wa_final-pdfd = wa_cardiology-zprodia.
*        wa_final-medi_adv = wa_cardiology-ztreatmlt.
        wa_resp_abnrm-resp_abnrmfnd = wa_cardiology-zrespabnrmfnd.
        wa_final-inv_plan = wa_cardiology-ztreatinvpln.
        wa_final-remarks = wa_cardiology-remarks.
        wa_final-ifother = wa_cardiology-others.
        wa_final-flw_date = wa_cardiology-fdate.
        wa_final-allergy = wa_cardiology-zallergy.

        SELECT SINGLE attachment FROM zdoctor_sign WHERE doctoruserid = @wa_cardiology-zcreatedby INTO @wa_final-signature.

        IF wa_cardiology-ztreathosp EQ 'YES'.
          wa_final-hr_no = '0'.
          wa_final-hr_yes = '1'.
        ELSEIF wa_cardiology-ztreathosp EQ 'NO'.
          wa_final-hr_no = '1'.
          wa_final-hr_yes = '0'.
        ENDIF.

        wa_final-elos = wa_cardiology-ztreatextmlen.
        wa_final-curr_date = sys_date.
        wa_final-curr_time = systime_local.

        IF wa_cardiology-zcardpalhrtnorm EQ 'NORMAL'.
          wa_poh-poh_nrm = 'Yes'.
          wa_poh-poh_abnrm = 'No'.
        ELSEIF wa_cardiology-zcardpalhrtnorm EQ 'ABNORMAL'.
          wa_poh-poh_nrm = 'No'.
          wa_poh-poh_abnrm = 'Yes'.
        ENDIF.

        IF wa_cardiology-zcadraushrtnorm EQ 'NORMAL'.
          wa_aoh-aoh_nrm = 'Yes'.
          wa_aoh-aoh_abnrm = 'No'.
        ELSEIF wa_cardiology-zcadraushrtnorm EQ 'ABNORMAL'.
          wa_aoh-aoh_nrm = 'No'.
          wa_aoh-aoh_abnrm = 'Yes'.
        ENDIF.

        IF wa_cardiology-zcardmeabpnorm EQ 'NORMAL'.
          wa_mobp-mobp_nrm = 'Yes'.
          wa_mobp-mobp_abnrm = 'No'.
        ELSEIF wa_cardiology-zcardmeabpnorm EQ 'ABNORMAL'.
          wa_mobp-mobp_nrm = 'No'.
          wa_mobp-mobp_abnrm = 'Yes'.
        ENDIF.


        IF wa_cardiology-zexamcaroartnorm EQ 'NORMAL'.
          wa_ca-ca_nrm = 'Yes'.
          wa_ca-ca_abnrm = 'No'.

        ELSEIF wa_cardiology-zexamcaroartnorm EQ 'ABNORMAL'.
          wa_ca-ca_nrm = 'No'.
          wa_ca-ca_abnrm = 'Yes'.
        ENDIF.

        IF wa_cardiology-zexamabdoaornorm = 'NORMAL'.
          wa_aba-aa_nrm = 'Yes'.
          wa_aba-aa_abnrm = 'No'.
        ELSEIF wa_cardiology-zexamabdoaornorm = 'ABNORMAL'.
          wa_aba-aa_nrm = 'No'.
          wa_aba-aa_abnrm = 'Yes'.
        ENDIF.

        IF wa_cardiology-zexamfemoartnorm EQ 'NORMAL'.
          wa_fa-fa_nrm = 'Yes'.
          wa_fa-fa_abnrm = 'No'.
        ELSEIF wa_cardiology-zexamfemoartnorm EQ 'ABNORMAL'.
          wa_fa-fa_nrm = 'No'.
          wa_fa-fa_abnrm = 'Yes'.
        ENDIF.

        IF wa_cardiology-zexampeadpulnorm EQ 'NORMAL'.
          wa_pp-pp_nrm = 'Yes'.
          wa_pp-pp_abnrm = 'No'.
        ELSEIF wa_cardiology-zexampeadpulnorm EQ 'ABNORMAL'.
          wa_pp-pp_nrm = 'No'.
          wa_pp-pp_abnrm = 'Yes'.
        ENDIF.

        IF wa_cardiology-zexamextperinorm EQ 'NORMAL'.
          wa_eop-eopeav_nrm = 'Yes'.
          wa_eop-eopeav_abnrm = 'No'.
        ELSEIF wa_cardiology-zexamextperinorm EQ 'ABNORMAL'.
          wa_eop-eopeav_nrm = 'No'.
          wa_eop-eopeav_abnrm = 'Yes'.
        ENDIF.

        IF wa_cardiology-zresparenorm = 'NORMAL'.
          wa_aore-aore_nrm = 'Yes'.
          wa_aore-aore_abnrm = 'No'.
        ELSEIF wa_cardiology-zresparenorm = 'ABNORMAL'.
          wa_aore-aore_nrm = 'No'.
          wa_aore-aore_abnrm = 'Yes'.
        ENDIF.

        IF wa_cardiology-zrespaolnorm EQ 'NORMAL'.
          wa_aol-aol_nrm = 'Yes'.
          wa_aol-aol_abnrm = 'No'.
        ELSEIF wa_cardiology-zrespaolnorm EQ 'ABNORMAL'.
          wa_aol-aol_nrm = 'No'.
          wa_aol-aol_abnrm = 'Yes'.
        ENDIF.

        APPEND wa_poh TO it_poh.
        CLEAR: wa_poh.

        APPEND wa_aoh TO it_aoh.
        CLEAR: wa_aoh.

        APPEND wa_mobp TO it_mobp.
        CLEAR: wa_mobp.

        APPEND wa_ca TO it_ca.
        CLEAR: wa_ca.

        APPEND wa_aba TO it_aba.
        CLEAR: wa_aba.

        APPEND wa_fa TO it_fa.
        CLEAR: wa_fa.

        APPEND wa_pp TO it_pp.
        CLEAR: wa_pp.


        APPEND wa_eop TO it_eop.
        CLEAR: wa_eop.

        APPEND wa_card_abnrm TO it_card_abnrm.
        CLEAR: wa_card_abnrm.

        APPEND wa_aore TO it_aore.
        CLEAR: wa_aore.

        APPEND wa_aol TO it_aol.
        CLEAR: wa_aol.

        APPEND wa_resp_abnrm TO it_resp_abnrm.
        CLEAR: wa_resp_abnrm.

        SELECT SINGLE * FROM zdoctor_sign WHERE doctoruserid = @wa_cardiology-zcreatedby INTO @DATA(user_details).
        SELECT SINGLE * FROM zvh_doctors WHERE doctorid = @user_details-doctorid
        INTO @DATA(doc_details).
        wa_final-doctor_name = doc_details-doctorname.
        wa_final-registration = doc_details-doctorreg.
        wa_final-degree = doc_details-doctordegree.
**********************************************************************
        SORT it_med_pdf BY slno ASCENDING.
        DATA(note_flag) = 1.
        LOOP AT it_med_pdf INTO DATA(wa_med_pdf).
          IF wa_med_pdf-productstatus IS NOT INITIAL.
            CONCATENATE wa_med_pdf-medcinname '(' wa_med_pdf-productstatus ')' INTO wa_medicine-medicine_name SEPARATED BY space.
          ELSE.
            wa_medicine-medicine_name = wa_med_pdf-medcinname.
          ENDIF.
          wa_medicine-route = wa_med_pdf-route.
          wa_medicine-dosage = wa_med_pdf-dosage.
          wa_medicine-value = wa_med_pdf-value.
          wa_medicine-duration = wa_med_pdf-duration.
          wa_medicine-when = wa_med_pdf-zwhen.
          IF wa_med_pdf-note IS NOT INITIAL.
            IF note_flag = 1.
              wa_note-notetxt = 'NOTE :'.
              note_flag += 1.
            ENDIF.
            CONCATENATE wa_med_pdf-medcinname ':' wa_med_pdf-note INTO wa_note-notevalue SEPARATED BY space.
            APPEND wa_note TO it_note.
            CLEAR:  wa_note.
          ENDIF.
          APPEND wa_medicine TO it_medicine.
          CLEAR: wa_medicine.

        ENDLOOP.


        MOVE-CORRESPONDING it_poh TO wa_final-poh.
        MOVE-CORRESPONDING it_aoh TO wa_final-aoh.
        MOVE-CORRESPONDING it_mobp TO wa_final-mobp.
        MOVE-CORRESPONDING it_ca TO wa_final-ca.
        MOVE-CORRESPONDING it_aba TO wa_final-aba.
        MOVE-CORRESPONDING it_fa TO wa_final-fa.
        MOVE-CORRESPONDING it_pp TO wa_final-pp.
        MOVE-CORRESPONDING it_eop TO wa_final-eop.
        MOVE-CORRESPONDING it_card_abnrm TO wa_final-card_abnrm.
        MOVE-CORRESPONDING it_aore TO wa_final-aore.
        MOVE-CORRESPONDING it_aol TO wa_final-aol.
        MOVE-CORRESPONDING it_resp_abnrm TO wa_final-resp_abnrm.
        MOVE-CORRESPONDING it_medicine TO wa_final-medicine.
        MOVE-CORRESPONDING it_note TO wa_final-note.


        DATA(lo_xml_conv) = cl_sxml_string_writer=>create( type = if_sxml=>co_xt_xml10 ).
        CALL TRANSFORMATION zopd_cardiology_trans SOURCE root = wa_final  RESULT XML lo_xml_conv.


        http_header_fields = VALUE #( ( name = 'token_type' value = 'bearer' )
*                                  ( NAME = IF_WEB_HTTP_HEADER=>CONTENT_TYPE VALUE =  |application/json|  )
                                     ( name = 'x-csrf-token' value = 'fetch' )
*(  name = 'DataServiceVer7sion' value = '2.0' )
                                     ).
        TRY.
            "create http destination by url; API endpoint for API sandbox
            DATA(lo_http_destination_rcpt) =
              cl_http_destination_provider=>create_by_url( 'https://sap-cloud-sp42aw1w.authentication.us10.hana.ondemand.com/oauth/token?grant_type=client_credentials' ).

            DATA(lo_web_http_client_rcpt) = cl_web_http_client_manager=>create_by_http_destination( lo_http_destination_rcpt ) .

            "adding headers
            DATA(lo_web_http_request_rcpt) = lo_web_http_client_rcpt->get_http_request( ).
            lo_web_http_request_rcpt->set_header_fields( VALUE #(
            (  name = 'Authorization' value = 'basic' )
*        (  NAME = 'DataServiceVersion' VALUE = '2.0' )
            (  name = 'Accept' value = 'application/json' )
            (  name = 'token_type' value = 'bearer' )
             ) ).


            " GET CSRF token
*        LO_WEB_HTTP_CLIENT->GET_HTTP_REQUEST( )->SET_URI_PATH( I_URI_PATH = RELATIVE_URL ).
            lo_web_http_client_rcpt->get_http_request( )->set_authorization_basic( i_username = 'sb-b924b7f4-d854-4c1d-b702-76fa16f90314!b303703|ads-xsappname!b65488'
            i_password = '067e266a-f22d-406e-966d-d68bff442dc7$e52Zq91IbnUxtS9FfyHGWrGp1Ma1gpL9fjvR5Co_7o8=' ).
            lo_web_http_client_rcpt->get_http_request( )->set_header_fields( http_header_fields ).


            DATA(http_response_rcpt) = lo_web_http_client_rcpt->execute( if_web_http_client=>post ).  "--> works
            DATA(http_status_code_rcpt) = http_response_rcpt->get_status( ).
            DATA(x_csrf_token_rcpt) =  http_response_rcpt->get_header_field( 'x-csrf-token' ).


            DATA(cookies_rcpt) = http_response_rcpt->get_cookies(  ).
            DATA(http_response_body_rcpt) =  http_response_rcpt->get_text( ).

            http_header_fields = VALUE #( ( name = if_web_http_header=>accept value = |application/json| )
                                  ( name = 'x-csrf-token' value =  x_csrf_token_rcpt )
                                  ).
            LOOP AT cookies_rcpt ASSIGNING FIELD-SYMBOL(<fs_cookies_rcpt>).
              lo_web_http_client_rcpt->get_http_request(  )->set_cookie( i_name = <fs_cookies_rcpt>-name i_path = <fs_cookies_rcpt>-path i_value = <fs_cookies_rcpt>-value
                                                          i_domain = <fs_cookies_rcpt>-domain i_expires = <fs_cookies_rcpt>-expires i_secure = <fs_cookies_rcpt>-secure ).
            ENDLOOP.
            lo_web_http_client_rcpt->get_http_request( )->set_header_fields( http_header_fields ).

            "set request method and execute request
            DATA(lo_web_http_response_rcpt) = lo_web_http_client_rcpt->execute( if_web_http_client=>get ).
            DATA(bearer_rcpt) = lo_web_http_response_rcpt->get_header_field( 'access_token' ).
            DATA(lv_response_rcpt) = lo_web_http_response_rcpt->get_text( ).
            DATA(lv_header_rcpt) = lo_web_http_response_rcpt->get_header_field( i_name = 'access_token' ).

          CATCH cx_http_dest_provider_error cx_web_http_client_error cx_web_message_error.
            "error handling
        ENDTRY.

        SPLIT lv_response_rcpt AT ',' INTO TABLE DATA(itab_rcpt).

        LOOP AT itab_rcpt INTO DATA(ls_tab_rcpt).

          IF sy-tabix EQ 1.
            SHIFT ls_tab_rcpt BY 17 PLACES LEFT.     "Deleting {"access_token":"
*        SHIFT LS_TAB by 1 places RIGHT.
            DATA(w_len_rcpt) = strlen( ls_tab_rcpt ).
            w_len_rcpt = w_len_rcpt - 1.
*        subtract 1 from W_LEN.
            DATA(lv_token_rcpt) = ls_tab_rcpt+0(w_len_rcpt).
*        DATA(Bearer_token) = 'Bearer' <token>
            CONCATENATE 'Bearer' lv_token_rcpt INTO DATA(bearer_token_rcpt) SEPARATED BY space.

          ENDIF.

        ENDLOOP.


**********************************************************************
*                           Call Adobe Form
**********************************************************************

* Start Changes by Ishani Jana

        " Prepare form name based on location
        DATA(lv_form_name) = COND string( WHEN wa_patient-zloc_detl = 'KOLKATA'
                                           THEN 'ZCARD'
                                          WHEN wa_patient-zloc_detl = 'SILIGURI'
                                           THEN 'ZSL_CARDIOLOGY' ).

        " Dynamically construct the endpoint string (Note the shorter URL path here)
        DATA(lv_endpoint1) = |https://adsrestapi-formsprocessing.cfapps.us10.hana.ondemand.com/v1/forms/{ lv_form_name }|.

* End Changes by Ishani Jana

        TRY.
            "create http destination by url; API endpoint for API sandbox
            DATA(lo_http_destination2_rcpt) = cl_http_destination_provider=>create_by_url( lv_endpoint1 ).           " Added by Ishani Jana
*              cl_http_destination_provider=>create_by_url( 'https://adsrestapi-formsprocessing.cfapps.us10.hana.ondemand.com/v1/forms/ZCARD' ).
            CLEAR lv_endpoint1.

            "create HTTP client by destination
            DATA(lo_web_http_client2_rcpt) = cl_web_http_client_manager=>create_by_http_destination( lo_http_destination2_rcpt ) .

            "adding headers
            DATA(lo_web_http_request2_rcpt) = lo_web_http_client2_rcpt->get_http_request( ).
            lo_web_http_request2_rcpt->set_header_fields( VALUE #(
(  name = if_web_http_header=>authorization value = bearer_token_rcpt )
(  name = 'TPUSER' value = 'sb-b924b7f4-d854-4c1d-b702-76fa16f90314!b303703|ads-xsappname!b65488' )
(  name = 'TPPASSWORD' value = '067e266a-f22d-406e-966d-d68bff442dc7$e52Zq91IbnUxtS9FfyHGWrGp1Ma1gpL9fjvR5Co_7o8=' )
(  name = 'DataServiceVersion' value = '2.0' )
(  name = if_web_http_header=>accept value = 'application/json' )
) ).

            "set request method and execute request
            DATA(lo_web_http_response2_rcpt) = lo_web_http_client2_rcpt->execute( if_web_http_client=>get ).
            DATA(lv_response2_rcpt) = lo_web_http_response2_rcpt->get_text( ).


            DATA lr_data_rcpt TYPE REF TO data.
            lr_data_rcpt = /ui2/cl_json=>generate(
              json        = lv_response2_rcpt
              pretty_name = /ui2/cl_json=>pretty_mode-camel_case
            ).
            IF lr_data_rcpt IS BOUND.
              ASSIGN lr_data_rcpt->* TO FIELD-SYMBOL(<data_rcpt>).
              __json2abap(
                EXPORTING
                  ir_input_data = <data_rcpt>
                CHANGING
                  cr_abap_data  = rs_form
              ).

            ENDIF.
          CATCH cx_http_dest_provider_error cx_web_http_client_error cx_web_message_error.
            "error handling
        ENDTRY.


        TRY.

            DATA(lv_endpoint2) = |https://adsrestapi-formsprocessing.cfapps.us10.hana.ondemand.com/v1/forms/{ lv_form_name }/templates/{ lv_form_name }|.   " Added by Ishani Jana
            "create http destination by url; API endpoint for API sandbox
            DATA(lo_http_destination3_rcpt) =
            cl_http_destination_provider=>create_by_url( lv_endpoint2 ).

            CLEAR lv_endpoint2.

*              cl_http_destination_provider=>create_by_url( 'https://adsrestapi-formsprocessing.cfapps.us10.hana.ondemand.com/v1/forms/ZCARD/templates/ZCARD' ).

            "create HTTP client by destination
            DATA(lo_web_http_client3_rcpt) = cl_web_http_client_manager=>create_by_http_destination( lo_http_destination3_rcpt ) .

            "adding headers
            DATA(lo_web_http_request3_rcpt) = lo_web_http_client3_rcpt->get_http_request( ).
            lo_web_http_request3_rcpt->set_header_fields( VALUE #(
            (  name = 'Authorization' value = bearer_token_rcpt )
(  name = 'TPUSER' value = 'sb-b924b7f4-d854-4c1d-b702-76fa16f90314!b303703|ads-xsappname!b65488' )
(  name = 'TPPASSWORD' value = '067e266a-f22d-406e-966d-d68bff442dc7$e52Zq91IbnUxtS9FfyHGWrGp1Ma1gpL9fjvR5Co_7o8=' )
(  name = 'DataServiceVersion' value = '2.0' )
(  name = 'Accept' value = 'application/json' )
(  name = 'Content-Type' value = 'application/json' )
) ).

            TRY.
              lo_web_http_request3_rcpt->set_text( '{"changeNotAllowed":false,"embedFont":0,"formLocale":"en_US","printQueue":"PRINT_QUEUE","formType":"print","printNotAllowed":false,"taggedPdf":1,"xdpTemplate":"YY1_ZPHARMACY_SALE/YY1_ZPHARMACY_SALE"}' ).
              CATCH  cx_web_message_error   INTO DATA(lx_msg_error_rcpt).

            ENDTRY.
            "set request method and execute request
            TRY.
                DATA(lo_web_http_response3_rcpt) = lo_web_http_client3_rcpt->execute( if_web_http_client=>get ).
              CATCH cx_web_http_client_error  INTO DATA(lx_httpclnt_rcpt).

            ENDTRY.
            DATA(lv_response3_rcpt) = lo_web_http_response3_rcpt->get_text( ).
*        data(lv_xml) = cl_web_http_utility=>encode_base64( LO_WEB_HTTP_RESPONSE3 )

          CATCH cx_http_dest_provider_error cx_web_http_client_error cx_web_message_error.
            "error handling
        ENDTRY.

        DATA lr_data2_rcpt TYPE REF TO data.
        lr_data2_rcpt = /ui2/cl_json=>generate(
          json        = lv_response3_rcpt
          pretty_name = /ui2/cl_json=>pretty_mode-camel_case
        ).
        IF lr_data2_rcpt IS BOUND.
          ASSIGN lr_data2_rcpt->* TO FIELD-SYMBOL(<data2_rcpt>).
          __json2abap(
            EXPORTING
              ir_input_data = <data2_rcpt>
            CHANGING
              cr_abap_data  = rs_template
          ).
        ENDIF.

        DATA(ls_output) = lo_xml_conv->get_output(  ).

        TRY.
            cl_fp_ads_util=>render_pdf(
              EXPORTING
                iv_locale       = 'en_US'
*               iv_pq_name      = 'PRINT_QUEUE'
                iv_xml_data     = ls_output
                iv_xdp_layout   = rs_template-xdp_template
                is_options      = VALUE #(
                trace_level = 2 "Use 0 in production environment
                )
              IMPORTING
                ev_trace_string = DATA(lv_trace)
                ev_pdf          = DATA(lv_pdf)
            ).

          CATCH cx_fp_ads_util.
            "handle exception
        ENDTRY.

        wa_cardiology-cardattachment = lv_pdf.
        wa_cardiology-cardmimetype = 'APPLICATION/PDF'.

        CONCATENATE wa_cardiology-opdbill '.PDF' INTO wa_cardiology-cardfilename.

        MODIFY lt_cardiology_pdf FROM wa_cardiology TRANSPORTING cardattachment cardmimetype cardfilename WHERE zuuid EQ wa_cardiology-zuuid.

        MODIFY ENTITIES OF zopd_i_cardiology IN LOCAL MODE
        ENTITY zopd_i_cardiology
        UPDATE FIELDS ( cardattachment cardmimetype cardfilename )
        WITH CORRESPONDING #( lt_cardiology_pdf )
        REPORTED DATA(report_pdf)
        FAILED DATA(failed_pdf).

        READ ENTITIES OF zopd_i_cardiology IN LOCAL MODE
        ENTITY zopd_i_cardiology
        ALL FIELDS WITH
        CORRESPONDING #( keys )
        RESULT DATA(final).

        result = VALUE #( FOR finals IN final
                 ( %tky   = finals-%tky
                   %param = finals ) ).
      ELSE.
        DATA reported_patient LIKE LINE OF reported-zopd_i_cardiology.

        reported_patient-%msg = new_message_with_text(
          severity = if_abap_behv_message=>severity-error
          text     = |Please Save The Data First| ).
*        REPORTED_PHAR_BILL_LI-%MSG = conv c( 'test |{ component_permission_request-name }|').

        APPEND reported_patient  TO reported-zopd_i_cardiology.

      ENDIF.
    ENDLOOP.

  ENDMETHOD.

  METHOD __json2abap.
    DATA(lo_input_struct)   = CAST cl_abap_structdescr( cl_abap_structdescr=>describe_by_data( p_data = ir_input_data ) ).
    DATA(lo_target_struct)  = CAST cl_abap_structdescr( cl_abap_structdescr=>describe_by_data( p_data = cr_abap_data ) ).
    LOOP AT lo_input_struct->components ASSIGNING FIELD-SYMBOL(<ls_component>).
      IF line_exists( lo_target_struct->components[ name = <ls_component>-name ] ).
        ASSIGN COMPONENT <ls_component>-name OF STRUCTURE ir_input_data TO FIELD-SYMBOL(<field_in_data>).
        ASSIGN COMPONENT <ls_component>-name OF STRUCTURE cr_abap_data TO FIELD-SYMBOL(<field_out_data>).
        IF lo_target_struct->components[ name = <ls_component>-name ]-type_kind = cl_abap_typedescr=>typekind_xstring.
          <field_out_data> = cl_web_http_utility=>decode_x_base64( <field_in_data>->* ).
        ELSE.
          <field_out_data> = <field_in_data>->*.
        ENDIF.
      ENDIF.
    ENDLOOP.
  ENDMETHOD.

  METHOD setpredefined_data.

    READ ENTITIES OF zopd_i_cardiology IN LOCAL MODE
       ENTITY zopd_i_cardiology ALL FIELDS WITH
       CORRESPONDING #( keys ) RESULT DATA(it_cardio).
    LOOP AT it_cardio INTO DATA(wa_cardio).

      SELECT SINGLE * FROM zvh_opd_bill WHERE opdbill = @wa_cardio-opdbill INTO @DATA(ls_pat_detl).
      SELECT SINGLE * FROM zopd_nurse_presc WHERE opdbill = @wa_cardio-opdbill INTO @DATA(ls_nur_detl).
      IF ls_nur_detl-painscore IS NOT INITIAL.
        DATA(pain_screen) = 'YES'.
      ENDIF.
      MODIFY ENTITIES OF zopd_i_cardiology IN LOCAL MODE
      ENTITY zopd_i_cardiology
      UPDATE FIELDS ( patientname gender zpatientid zbilldate doctorname zage zageunit
                      zphysbp zphysubp zphyprr zphyres zphytemp zphyht zphywt zphynote
                       zpainscore zpainscrn  )
      WITH VALUE #( ( %key = wa_cardio-%key
                      %is_draft         = wa_cardio-%is_draft
                      patientname       = ls_pat_detl-patientname
                      gender            = ls_pat_detl-gender
                      zpatientid        = ls_pat_detl-patientid
                      zbilldate         = ls_pat_detl-opddate
                      doctorname        = ls_pat_detl-doctorname
                      zage              = ls_pat_detl-age
                      zageunit          = ls_pat_detl-age_unit
                      zphysubp          =  ls_nur_detl-bodypres
                      zphytemp          =  ls_nur_detl-bodytemp
                      zphyres           =  ls_nur_detl-resprate
                      zphyht            =  ls_nur_detl-height
                      zphywt            =  ls_nur_detl-weight
                      zphyprr           =  ls_nur_detl-pulse
                      zphynote          =  ls_nur_detl-emrnote
                      zpainscore        =  ls_nur_detl-painscore
                      zpainscrn         =  pain_screen
*
                  %control  = VALUE #(
                      patientname       = if_abap_behv=>mk-on
                      gender            = if_abap_behv=>mk-on
                      zpatientid        = if_abap_behv=>mk-on
                      zbilldate         = if_abap_behv=>mk-on
                      doctorname        = if_abap_behv=>mk-on
                      zage              = if_abap_behv=>mk-on
                      zageunit          = if_abap_behv=>mk-on
                      zphysubp           = if_abap_behv=>mk-on
                      zphytemp           = if_abap_behv=>mk-on
                      zphyres            = if_abap_behv=>mk-on
                      zphyht             = if_abap_behv=>mk-on
                      zphywt             = if_abap_behv=>mk-on
                      zphyprr            = if_abap_behv=>mk-on
                      zphynote           = if_abap_behv=>mk-on
                      zpainscore         = if_abap_behv=>mk-on
                      zpainscrn          = if_abap_behv=>mk-on
                       ) ) ).
    ENDLOOP.

  ENDMETHOD.

  METHOD earlynumbering_cba_parent.

    SELECT opdbill, slno FROM zopd_med_dt
      FOR ALL ENTRIES IN @entities
      WHERE opdbill = @entities-opdbill
       INTO TABLE @DATA(lt_tab).
    DATA lv_itemno TYPE zopd_doc_ser-slno.
    DATA lva TYPE zopd_doc_ser-slno.
    DATA lva2 TYPE zopd_doc_ser-slno.
    DATA(lt_final_keys) = entities.
    LOOP AT lt_final_keys INTO DATA(ls_final_key) .

      SELECT MAX( slno ) FROM zopd_cardio_med
       WHERE opd_bill = @ls_final_key-opdbill
       INTO @DATA(lv_itemno_db).

      SELECT MAX( slno ) FROM @lt_tab AS itemkeys
       WHERE opdbill = @ls_final_key-opdbill
       INTO @DATA(lv_itemno_dt).

      SORT : ls_final_key-%target BY slno ASCENDING.
      LOOP AT ls_final_key-%target INTO DATA(ls_item).

        IF ls_item-%is_draft = if_abap_behv=>mk-on.

*         lv_itemno = lv_itemno_dt + 1.

**************** added by ashwini*************************

          IF lva2 = lv_itemno_dt.
            lv_itemno = lv_itemno + 1.
          ENDIF.
          IF lva2 <> lv_itemno_dt.
            lv_itemno = lv_itemno_dt + 1.
            lva2 = lv_itemno_dt.
          ENDIF.
*****************************************************

        ELSE.
          lv_itemno = lv_itemno_db + 1.
          lv_itemno_db += 1.
        ENDIF.
        IF lt_tab IS NOT INITIAL.
          ls_item-slno = lv_itemno.
        ELSE.
          lva = lva + 1 .
          ls_item-slno = lva.
        ENDIF.
        ls_item-opdbill = ls_final_key-opdbill.

        APPEND VALUE #( %cid = ls_item-%cid  %is_draft = ls_item-%is_draft %key = ls_item-%key  ) TO mapped-zopd_i_cardio_medicine.

      ENDLOOP.
      CLEAR : lv_itemno_db.
    ENDLOOP.

  ENDMETHOD.

  METHOD get_global_authorizations.

    TRY.
        DATA(lv_user_bp) = cl_abap_context_info=>get_user_business_partner_id( ).
      CATCH cx_abap_context_info_error.
        ""handle exception
    ENDTRY.
    SELECT SINGLE * FROM zauth_admin_tab
    WHERE appname = 'CARD'
    AND userid = @lv_user_bp
    INTO @DATA(ls_auth).
*    IF requested_authorizations-%action-receipt = if_abap_behv=>mk-on.
    IF requested_authorizations-%create = if_abap_behv=>mk-on.
      IF ls_auth-createflag = abap_true.
        result-%create =  if_abap_behv=>auth-allowed.
      ELSE.
        result-%create =  if_abap_behv=>auth-unauthorized .
      ENDIF.
    ENDIF.

    IF  requested_authorizations-%update = if_abap_behv=>mk-on.
      IF ls_auth-updateflag = abap_true.
        result-%update =  if_abap_behv=>auth-allowed.
      ELSE.
        result-%update =  if_abap_behv=>auth-unauthorized .
      ENDIF.
    ENDIF.

*        IF  requested_authorizations-%action-Edit = if_abap_behv=>mk-on.
*      IF ls_auth-readflag = abap_true.
*        result-%action-Edit =  if_abap_behv=>auth-allowed.
*      ELSE.
*        result-%action-Edit =  if_abap_behv=>auth-unauthorized .
*      ENDIF.
*    ENDIF.


    IF requested_authorizations-%delete = if_abap_behv=>mk-on.
      IF ls_auth-deleteflag = abap_true.
        result-%delete =  if_abap_behv=>auth-allowed.
      ELSE.
        result-%delete =  if_abap_behv=>auth-unauthorized .
      ENDIF.
    ENDIF."

    IF requested_authorizations-%action-cardio = if_abap_behv=>mk-on.
      IF ls_auth-readflag = abap_true.
        result-%action-cardio =  if_abap_behv=>auth-allowed.
      ELSE.
        result-%action-cardio =  if_abap_behv=>auth-unauthorized .
      ENDIF.
    ENDIF."

  ENDMETHOD.
********************************************************************************************
  METHOD get_data. ""added by ashwini

    READ ENTITIES OF zopd_i_cardiology IN LOCAL MODE  ""zopd_i_cardio_thoracic ,
      ENTITY zopd_i_cardiology
      ALL FIELDS WITH
      CORRESPONDING #( keys ) RESULT DATA(it_data).

    LOOP AT it_data INTO DATA(wa_data).

      IF it_data[ 1 ]-predata = 'Yes'.

        SELECT patient_id FROM zopd_bill  ""
        FOR ALL ENTRIES IN @keys
          WHERE opd_bill = @keys-opdbill
          INTO  @DATA(it_pat).
        ENDSELECT.

        SELECT * FROM zcardiology """zopd_card_thaor
        WHERE patientid = @it_pat "patientid
        INTO TABLE @DATA(it_card).

        SORT it_card BY zcreatedat DESCENDING.

        READ TABLE it_card INDEX 1 INTO DATA(ls_card).

***-------------Child -----------------------------*


        READ ENTITIES OF zopd_i_cardiology IN LOCAL MODE """zopd_i_cardio_thoracic
         ENTITY zopd_i_cardiology BY \_parent """zopd_i_cardio_thoracic
         ALL FIELDS
         WITH CORRESPONDING #( keys )
         RESULT DATA(lt_child).


        SELECT * FROM zopd_cardio_med """zopd_card_th_med ,zopd_med_dt
         WHERE opd_bill = @ls_card-opd_bill
        INTO TABLE @DATA(it_item).

        SORT it_item BY slno ASCENDING.
*---------------------------------------Parent --------------------------------------
        MODIFY ENTITIES OF zopd_i_cardiology IN LOCAL MODE ""zopd_i_cardio_thoracic
           ENTITY zopd_i_cardiology ""zopd_i_cardio_thoracic

     UPDATE FIELDS ( zchiefcomp zhistprstill  zpainscrn zpainscore zpainmngt  zpainloc  zpaindura zpainchar zpainfreq  zpastmedhist zfamilyhist   zsocialhist
                     zcurrmedi zallergy zphysbp  zphysubp zphyprr  zphyres zphytemp zphyht zphywt zgapdeve zgapnutri zgapothers zcardpalhrtnorm zcardpalhrtabnrm
                     zcadraushrtnorm  zcadraushrtabnrm zcardmeabpnorm  zcardmeabpabnrm  zexamcaroartnorm zexamcaroartabnrm zexamabdoaornorm  zexamabdoaorabnrm
                     zexamfemoartnorm  zexamfemoartabnrm zexampeadpulnorm zexampeadpulabnrm zexamextperinorm zexamextperiabnrm zcardabnrmfnd zresparenorm
                     zrespareabnrm  zrespaolnorm  zrespaolabnrm  zrespabnrmfnd  zosef zprodia  ztreatinvpln  ztreatmlt  ztreathosp  ztreatextmlen   remarks
                     others  fdate  )


*
           WITH VALUE #( ( %key      = wa_data-%key
                    %is_draft = wa_data-%is_draft


                           zchiefcomp         = ls_card-zchief_comp
                           zhistprstill       = ls_card-zhist_prst_ill
                           zpainscrn          = ls_card-zpain_scrn
                           zpainscore         = ls_card-zpain_score
                           zpainmngt          = ls_card-zpain_mngt
                           zpainloc           = ls_card-zpain_loc
                           zpaindura          = ls_card-zpain_dura
                           zpainchar          = ls_card-zpain_char
                           zpainfreq          = ls_card-zpain_freq
                           zpastmedhist       = ls_card-zpast_med_hist
                           zfamilyhist        = ls_card-zfamily_hist
                           zsocialhist        = ls_card-zsocial_hist
                           zcurrmedi          = ls_card-zcurr_medi
                           zallergy           = ls_card-zallergy
                           zphysbp            = ls_card-zphy_sbp
                           zphysubp           = ls_card-zphy_subp
                           zphyprr            = ls_card-zphy_prr
                           zphyres            = ls_card-zphy_res
                           zphytemp           = ls_card-zphy_temp
                           zphyht             = ls_card-zphy_ht
                           zphywt             = ls_card-zphy_wt
                           zgapdeve           = ls_card-zgap_deve
                           zgapnutri          = ls_card-zgap_nutri
                           zgapothers         = ls_card-zgap_others
                           zcardpalhrtnorm    = ls_card-zcard_pal_hrt_norm
                           zcardpalhrtabnrm   = ls_card-zcard_pal_hrt_abnrm
                           zcadraushrtnorm    = ls_card-zcadr_aus_hrt_norm
                           zcadraushrtabnrm   = ls_card-zcadr_aus_hrt_abnrm
                           zcardmeabpnorm     = ls_card-zcard_mea_bp_norm
                           zcardmeabpabnrm    = ls_card-zcard_mea_bp_abnrm
                           zexamcaroartnorm   = ls_card-zexam_caro_art_norm
                           zexamcaroartabnrm  = ls_card-zexam_caro_art_abnrm
                           zexamabdoaornorm   = ls_card-zexam_abdo_aor_norm
                           zexamabdoaorabnrm  = ls_card-zexam_abdo_aor_abnrm
                           zexamfemoartnorm   = ls_card-zexam_caro_art_norm
                           zexamfemoartabnrm  = ls_card-zexam_femo_art_abnrm
                           zexampeadpulnorm   = ls_card-zexam_pead_pul_norm
                           zexampeadpulabnrm  = ls_card-zexam_pead_pul_abnrm
                           zexamextperinorm   = ls_card-zexam_ext_peri_norm
                           zexamextperiabnrm  = ls_card-zexam_ext_peri_abnrm
                           zcardabnrmfnd      = ls_card-zcard_abnrm_fnd
                           zresparenorm       = ls_card-zresp_are_norm
                           zrespaolnorm       = ls_card-zresp_aol_norm
                           zrespaolabnrm      = ls_card-zresp_aol_abnrm
                           zrespabnrmfnd      = ls_card-zresp_abnrm_fnd
                           zosef              = ls_card-zosef
                           zprodia            = ls_card-zpro_dia
                           ztreatinvpln       = ls_card-ztreat_inv_pln
                           ztreatmlt          = ls_card-ztreat_mlt
                           ztreathosp         = ls_card-ztreat_hosp
                           ztreatextmlen      = ls_card-ztreat_extm_len
                           remarks            = ls_card-remarks
                           others             = ls_card-others
                           fdate              = ls_card-fdate
*
                      %control  = VALUE #(


                           zchiefcomp         = if_abap_behv=>mk-on
                           zhistprstill       = if_abap_behv=>mk-on
                           zpainscrn          = if_abap_behv=>mk-on
                           zpainscore         = if_abap_behv=>mk-on
                           zpainmngt          = if_abap_behv=>mk-on
                           zpainloc           = if_abap_behv=>mk-on
                           zpaindura          = if_abap_behv=>mk-on
                           zpainchar          = if_abap_behv=>mk-on
                           zpainfreq          = if_abap_behv=>mk-on
                           zpastmedhist       = if_abap_behv=>mk-on
                           zfamilyhist        = if_abap_behv=>mk-on
                           zsocialhist        = if_abap_behv=>mk-on
                           zcurrmedi          = if_abap_behv=>mk-on
                           zallergy           = if_abap_behv=>mk-on
                           zphysbp            = if_abap_behv=>mk-on
                           zphysubp           = if_abap_behv=>mk-on
                           zphyprr            = if_abap_behv=>mk-on
                           zphyres            = if_abap_behv=>mk-on
                           zphytemp           = if_abap_behv=>mk-on
                           zphyht             = if_abap_behv=>mk-on
                           zphywt             = if_abap_behv=>mk-on
                           zgapdeve           = if_abap_behv=>mk-on
                           zgapnutri          = if_abap_behv=>mk-on
                           zgapothers         = if_abap_behv=>mk-on
                           zcardpalhrtnorm    = if_abap_behv=>mk-on
                           zcardpalhrtabnrm   = if_abap_behv=>mk-on
                           zcadraushrtnorm    = if_abap_behv=>mk-on
                           zcadraushrtabnrm   = if_abap_behv=>mk-on
                           zcardmeabpnorm     = if_abap_behv=>mk-on
                           zcardmeabpabnrm    = if_abap_behv=>mk-on
                           zexamcaroartnorm   = if_abap_behv=>mk-on
                           zexamcaroartabnrm  = if_abap_behv=>mk-on
                           zexamabdoaornorm   = if_abap_behv=>mk-on
                           zexamabdoaorabnrm  = if_abap_behv=>mk-on
                           zexamfemoartnorm   = if_abap_behv=>mk-on
                           zexamfemoartabnrm  = if_abap_behv=>mk-on
                           zexampeadpulnorm   = if_abap_behv=>mk-on
                           zexampeadpulabnrm  = if_abap_behv=>mk-on
                           zexamextperinorm   = if_abap_behv=>mk-on
                           zexamextperiabnrm  = if_abap_behv=>mk-on
                           zcardabnrmfnd      = if_abap_behv=>mk-on
                           zresparenorm       = if_abap_behv=>mk-on
                           zrespaolnorm       = if_abap_behv=>mk-on
                           zrespaolabnrm      = if_abap_behv=>mk-on
                           zrespabnrmfnd      = if_abap_behv=>mk-on
                           zosef              = if_abap_behv=>mk-on
                           zprodia            = if_abap_behv=>mk-on
                           ztreatinvpln       = if_abap_behv=>mk-on
                           ztreatmlt          = if_abap_behv=>mk-on
                           ztreathosp         = if_abap_behv=>mk-on
                           ztreatextmlen      = if_abap_behv=>mk-on
                           remarks            = if_abap_behv=>mk-on
                           others             = if_abap_behv=>mk-on
                           fdate              = if_abap_behv=>mk-on
                            ) ) ).
**-----------------------------WORKING CODE -------------------------------------------*
*
        LOOP AT it_item INTO DATA(ls_item).
          READ TABLE lt_child INTO DATA(ls_child) WITH KEY opdbill = ls_item-opd_bill.

          ls_child-%is_draft  = '01'.
          ls_child-predata    = 'Yes'.
          ls_child-zuuid      = wa_data-zuuid.
          ls_child-opdbill   = wa_data-opdbill.
          ls_child-slno       = ls_item-slno.
          ls_child-medcinname = ls_item-medcinname.
          ls_child-route      = ls_item-route.
          ls_child-dosage     = ls_item-dosage.
          ls_child-value      = ls_item-value.
          ls_child-duration   = ls_item-duration.
          ls_child-zwhen      = ls_item-zwhen.
          ls_child-note       = ls_item-note.
          ls_child-medcinname = ls_item-medcinname.
          APPEND ls_child TO lt_child.

          CLEAR: ls_child,ls_item.
        ENDLOOP.



        " Assuming you already have wa_data (parent) and lt_child (table of child records)

        MODIFY ENTITIES OF zopd_i_cardiology IN LOCAL MODE
          ENTITY zopd_i_cardiology
            CREATE BY \_parent
              AUTO FILL CID
              FIELDS ( medcinname route dosage value duration zwhen note )
             WITH VALUE #(
               FOR ls_c IN lt_child
                 ( %is_draft = if_abap_behv=>mk-on
                   %key      = wa_data-%key          " parent key
                   %target   = VALUE #(
                      ( %is_draft = if_abap_behv=>mk-on
                        medcinname = ls_c-medcinname
                        route      = ls_c-route
                        dosage     = ls_c-dosage
                        value      = ls_c-value
                        duration   = ls_c-duration
                        zwhen      = ls_c-zwhen
                        note       = ls_c-note
                       %control = VALUE #(
                         medcinname = if_abap_behv=>mk-on
                          route      = if_abap_behv=>mk-on
                          dosage     = if_abap_behv=>mk-on
                          value      = if_abap_behv=>mk-on
                          duration   = if_abap_behv=>mk-on
                          zwhen      = if_abap_behv=>mk-on
                          note       = if_abap_behv=>mk-on
                        )
                      )
                    )
                  )
              )
          REPORTED DATA(it_reported)
          FAILED DATA(it_failed)
          MAPPED DATA(it_mapped).



      ENDIF.
    ENDLOOP.

  ENDMETHOD.

  METHOD mandatory_field_check.
    DATA permission_request TYPE STRUCTURE FOR PERMISSIONS REQUEST zopd_i_cardiology.
    DATA reported_patient LIKE LINE OF reported-zopd_i_cardiology.
    DATA(description_permission_request) = CAST cl_abap_structdescr( cl_abap_typedescr=>describe_by_data_ref( REF #( permission_request-%field ) ) ).
    DATA(components_permission_request) = description_permission_request->get_components(  ).

    LOOP AT components_permission_request INTO DATA(component_permission_request).
      permission_request-%field-(component_permission_request-name) = if_abap_behv=>mk-on.
    ENDLOOP.

    " Get current field values
    READ ENTITIES OF zopd_i_cardiology IN LOCAL MODE
    ENTITY zopd_i_cardiology
      ALL FIELDS
      WITH CORRESPONDING #( keys )
      RESULT DATA(entities).

    LOOP AT entities INTO DATA(entity).

      GET PERMISSIONS ONLY INSTANCE FEATURES ENTITY zopd_i_cardiology
                FROM VALUE #( ( %key = entity-%key  ) )
                REQUEST permission_request
                RESULT DATA(permission_result)
                FAILED DATA(failed_permission_result)
                REPORTED DATA(reported_permission_result).

      LOOP AT components_permission_request INTO component_permission_request.

        "permission result for instances (field ( features : instance ) MandFieldInstfeat;) is stored in an internal table.
        "So we have to retrieve the information for the current entity
        "whereas the global information (field ( mandatory ) MandFieldBdef;) is stored in a structure

        IF ( permission_result-instances[ KEY entity opdbill = entity-opdbill zuuid = entity-zuuid  ]-%field-(component_permission_request-name) = if_abap_behv=>fc-f-mandatory OR
             permission_result-global-%field-(component_permission_request-name) = if_abap_behv=>fc-f-mandatory ) AND
             entity-(component_permission_request-name) IS INITIAL.

          APPEND VALUE #( %tky = entity-%tky ) TO failed-zopd_i_cardiology.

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

          APPEND reported_patient  TO reported-zopd_i_cardiology.

        ENDIF.
      ENDLOOP.

    ENDLOOP.
  ENDMETHOD.
ENDCLASS.
