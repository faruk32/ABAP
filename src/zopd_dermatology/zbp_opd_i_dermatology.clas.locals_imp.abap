CLASS lhc_zopd_i_dermatology DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.

    METHODS get_instance_features FOR INSTANCE FEATURES
      IMPORTING keys REQUEST requested_features FOR zopd_i_dermatology RESULT result.

    METHODS get_instance_authorizations FOR INSTANCE AUTHORIZATION
      IMPORTING keys REQUEST requested_authorizations FOR zopd_i_dermatology RESULT result.
    METHODS dermatology FOR MODIFY
      IMPORTING keys FOR ACTION zopd_i_dermatology~dermatology.
    METHODS setpredefined_data FOR DETERMINE ON MODIFY
      IMPORTING keys FOR zopd_i_dermatology~setpredefined_data.
    METHODS get_global_authorizations FOR GLOBAL AUTHORIZATION
      IMPORTING REQUEST requested_authorizations FOR zopd_i_dermatology RESULT result.
    METHODS fetchpreviousdata FOR DETERMINE ON MODIFY
      IMPORTING keys FOR zopd_i_dermatology~fetchpreviousdata.
    METHODS earlynumbering_cba_med FOR NUMBERING
      IMPORTING entities FOR CREATE zopd_i_dermatology\_med.

    METHODS:
      __json2abap
        IMPORTING
          ir_input_data TYPE data
        CHANGING
          cr_abap_data  TYPE data.

ENDCLASS.

CLASS lhc_zopd_i_dermatology IMPLEMENTATION.

  METHOD get_instance_features.

    READ ENTITIES OF zopd_i_dermatology IN LOCAL MODE
 ENTITY zopd_i_dermatology
 ALL  FIELDS
 WITH CORRESPONDING #( keys )
 RESULT DATA(lt_derma).

    LOOP AT lt_derma ASSIGNING FIELD-SYMBOL(<fs_derma>).
      APPEND VALUE #( %tky = <fs_derma>-%tky

              %field-zpain_score = COND #( WHEN <fs_derma>-zpain_scrn = 'YES'
                                   THEN if_abap_behv=>fc-f-mandatory
                                   ELSE if_abap_behv=>fc-f-read_only )
              %field-ztreat_extm_len = COND #( WHEN <fs_derma>-ztreat_hosp = 'YES'
                                   THEN if_abap_behv=>fc-f-mandatory
                                   ELSE if_abap_behv=>fc-f-read_only )
              %field-patientname = COND #( WHEN <fs_derma>-patientname IS NOT INITIAL
                                   THEN if_abap_behv=>fc-f-read_only
                                   ELSE if_abap_behv=>fc-f-mandatory )
              %field-patientid = COND #( WHEN <fs_derma>-patientid IS NOT INITIAL
                                   THEN if_abap_behv=>fc-f-read_only
                                   ELSE if_abap_behv=>fc-f-mandatory )
              %field-gender = COND #( WHEN <fs_derma>-gender IS NOT INITIAL
                                   THEN if_abap_behv=>fc-f-read_only
                                   ELSE if_abap_behv=>fc-f-mandatory )
              %field-zage = COND #( WHEN <fs_derma>-zage IS NOT INITIAL
                                   THEN if_abap_behv=>fc-f-read_only
                                   ELSE if_abap_behv=>fc-f-mandatory )
              %field-zage_unit = COND #( WHEN <fs_derma>-zage_unit IS NOT INITIAL
                                   THEN if_abap_behv=>fc-f-read_only
                                   ELSE if_abap_behv=>fc-f-mandatory )
              %field-payername = COND #( WHEN <fs_derma>-payername IS NOT INITIAL
                                   THEN if_abap_behv=>fc-f-read_only
                                   ELSE if_abap_behv=>fc-f-mandatory )
             %field-doctorname = COND #( WHEN <fs_derma>-doctorname IS NOT INITIAL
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
    WHERE appname = 'DERMA'
    AND userid = @lv_user_bp
    INTO @DATA(ls_auth_seritem).

    READ ENTITIES OF zopd_i_dermatology IN LOCAL MODE
    ENTITY zopd_i_dermatology ALL FIELDS WITH
    CORRESPONDING #( keys ) RESULT DATA(lt_card).
    LOOP AT  lt_card INTO DATA(ls_card).

      APPEND VALUE #(
    %tky = ls_card-%tky



   %action-edit  = COND #( WHEN ls_auth_seritem-updateflag = abap_true
                                   THEN if_abap_behv=>fc-o-enabled
                                   ELSE if_abap_behv=>fc-o-disabled )
    %action-dermatology  = COND #( WHEN ls_card-%is_draft = if_abap_behv=>mk-off OR ls_auth_seritem-readflag = abap_true
                                   THEN if_abap_behv=>fc-o-enabled
                                   ELSE if_abap_behv=>fc-o-disabled )
   %update = COND #(  WHEN ls_auth_seritem-updateflag  = abap_true
                                   THEN if_abap_behv=>fc-o-enabled
                                   ELSE if_abap_behv=>fc-o-disabled )
   %delete = COND #(  WHEN ls_auth_seritem-deleteflag  = abap_true
                                   THEN if_abap_behv=>fc-o-enabled
                                   ELSE if_abap_behv=>fc-o-disabled )
    ) TO result.

    ENDLOOP.

  ENDMETHOD.

  METHOD get_instance_authorizations.
  ENDMETHOD.

  METHOD dermatology.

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
    TYPES: BEGIN OF ty_wdwnab,
             cons_abnrmfnd TYPE string,
           END OF ty_wdwnab,

           BEGIN OF ty_dcocab,
             extream_abnrmfnd TYPE string,
           END OF ty_dcocab,

           BEGIN OF ty_aaoab,
             neu_abnrmfnd TYPE string,
           END OF ty_aaoab,

           BEGIN OF ty_nclab,
             eye_abnrmfnd TYPE string,
           END OF ty_nclab,

           BEGIN OF ty_tnmab,
             neck_abnrmfnd TYPE string,
           END OF ty_tnmab,


           BEGIN OF ty_lympab,
             lym_abnrmfnd TYPE string,
           END OF ty_lympab,

           BEGIN OF ty_acolab,
             gastro_abnrmfnd TYPE string,
           END OF ty_acolab,

           BEGIN OF ty_prab,
             cardio_abnrmfnd TYPE string,
           END OF ty_prab,

           BEGIN OF ty_nltgtab,
             ear_abnrmfnd TYPE string,
           END OF ty_nltgtab,

           BEGIN OF ty_jmnab,
             muscu_abnrmfnd TYPE string,
           END OF ty_jmnab,
           BEGIN OF ty_lympvalue,
             neck_yes    TYPE c LENGTH 1,
             axillae_yes TYPE c LENGTH 1,
             groin_yes   TYPE c LENGTH 1,
           END OF ty_lympvalue.

    TYPES: BEGIN OF ty_rtvs,
             rtvs_nrm   TYPE c LENGTH 3,
             rtvs_abnrm TYPE c LENGTH 3,
           END OF ty_rtvs,

           BEGIN OF ty_wdwn,
             wdwn_nrm   TYPE c LENGTH 3,
             wdwn_abnrm TYPE c LENGTH 3,
           END OF ty_wdwn,

           BEGIN OF ty_dcoc,
             dcoc_nrm   TYPE c LENGTH 3,
             dcoc_abnrm TYPE c LENGTH 3,
           END OF ty_dcoc,

           BEGIN OF ty_appa,
             appa_nrm   TYPE c LENGTH 3,
             appa_abnrm TYPE c LENGTH 3,
           END OF ty_appa,

           BEGIN OF ty_aao,
             aao_nrm   TYPE c LENGTH 3,
             aao_abnrm TYPE c LENGTH 3,
           END OF ty_aao,

           BEGIN OF ty_ncl,
             ncl_nrm   TYPE c LENGTH 3,
             ncl_abnrm TYPE c LENGTH 3,
           END OF ty_ncl,

           BEGIN OF ty_tnm,
             tnm_nrm   TYPE c LENGTH 3,
             tnm_abnrm TYPE c LENGTH 3,
           END OF ty_tnm,

           BEGIN OF ty_acol,
             acol_nrm   TYPE c LENGTH 3,
             acol_abnrm TYPE c LENGTH 3,
           END OF ty_acol,

           BEGIN OF ty_pepi,
             pepi_nrm   TYPE c LENGTH 3,
             pepi_abnrm TYPE c LENGTH 3,
           END OF ty_pepi,

           BEGIN OF ty_pr,
             pr_nrm   TYPE c LENGTH 3,
             pr_abnrm TYPE c LENGTH 3,
           END OF ty_pr,

           BEGIN OF ty_noom,
             noom_nrm   TYPE c LENGTH 3,
             noom_abnrm TYPE c LENGTH 3,
           END OF ty_noom,

           BEGIN OF ty_nltgt,
             nltgt_nrm   TYPE c LENGTH 3,
             nltgt_abnrm TYPE c LENGTH 3,
           END OF ty_nltgt,

           BEGIN OF ty_jmn,
             jmn_nrm   TYPE c LENGTH 3,
             jmn_abnrm TYPE c LENGTH 3,
           END OF ty_jmn,

           BEGIN OF ty_nsbh,
             nsbh_nrm   TYPE c LENGTH 3,
             nsbh_abnrm TYPE c LENGTH 3,
           END OF ty_nsbh,

           BEGIN OF ty_nn,
             nn_nrm   TYPE c LENGTH 3,
             nn_abnrm TYPE c LENGTH 3,
           END OF ty_nn,

           BEGIN OF ty_ipss,
             ipss_nrm   TYPE c LENGTH 3,
             ipss_abnrm TYPE c LENGTH 3,
           END OF ty_ipss,

           BEGIN OF ty_hfn,
             hfn_nrm   TYPE c LENGTH 3,
             hfn_abnrm TYPE c LENGTH 3,
           END OF ty_hfn,

           BEGIN OF ty_nin,
             nin_nrm   TYPE c LENGTH 3,
             nin_abnrm TYPE c LENGTH 3,
           END OF ty_nin,

           BEGIN OF ty_cban,
             cban_nrm   TYPE c LENGTH 3,
             cban_abnrm TYPE c LENGTH 3,
           END OF ty_cban,

           BEGIN OF ty_abn,
             abn_nrm   TYPE c LENGTH 3,
             abn_abnrm TYPE c LENGTH 3,
           END OF ty_abn,

           BEGIN OF ty_ggbn,
             ggbn_nrm   TYPE c LENGTH 3,
             ggbn_abnrm TYPE c LENGTH 3,
           END OF ty_ggbn,

           BEGIN OF ty_back,
             bin_nrm   TYPE c LENGTH 3,
             bin_abnrm TYPE c LENGTH 3,
           END OF ty_back,

           BEGIN OF ty_ruen,
             ruen_nrm   TYPE c LENGTH 3,
             ruen_abnrm TYPE c LENGTH 3,
           END OF ty_ruen,

           BEGIN OF ty_luen,
             luen_nrm   TYPE c LENGTH 3,
             luen_abnrm TYPE c LENGTH 3,
           END OF ty_luen,

           BEGIN OF ty_rlen,
             rlen_nrm   TYPE c LENGTH 3,
             rlen_abnrm TYPE c LENGTH 3,
           END OF ty_rlen,

           BEGIN OF ty_llen,
             llen_nrm   TYPE c LENGTH 3,
             llen_abnrm TYPE c LENGTH 3,
           END OF ty_llen,

           BEGIN OF ty_skin_abnrm,
             skin_abnrmfnd TYPE c LENGTH 500,
           END OF ty_skin_abnrm.

    TYPES : BEGIN OF ty_med_head,
              med_head_name TYPE c LENGTH 50,
              med_head_rout TYPE c LENGTH 50,
              med_head_fre  TYPE c LENGTH 50,
              med_head_valu TYPE c LENGTH 50,
              med_head_dur  TYPE c LENGTH 50,
              med_head_when TYPE c LENGTH 50,
            END OF ty_med_head.
    TYPES : BEGIN OF ty_med_item,
              med_name  TYPE c LENGTH 255,
              med_route TYPE c LENGTH 50,
              med_fre   TYPE c LENGTH 50,
              med_valu  TYPE c LENGTH 50,
              med_dur   TYPE c LENGTH 50,
              med_when  TYPE c LENGTH 50,
            END OF ty_med_item.
    TYPES : BEGIN OF ty_note,
              notetxt   TYPE c LENGTH 20,
              notevalue TYPE c LENGTH 1000,
            END OF ty_note.

    DATA: it_rtvs       TYPE STANDARD TABLE OF ty_rtvs,
          wa_rtvs       TYPE ty_rtvs,
          it_wdwn       TYPE STANDARD TABLE OF ty_wdwn,
          wa_wdwn       TYPE ty_wdwn,
          it_dcoc       TYPE STANDARD TABLE OF ty_dcoc,
          wa_dcoc       TYPE ty_dcoc,
          it_appa       TYPE STANDARD TABLE OF ty_appa,
          wa_appa       TYPE ty_appa,
          it_aao        TYPE STANDARD TABLE OF ty_aao,
          wa_aao        TYPE ty_aao,
          it_ncl        TYPE STANDARD TABLE OF ty_ncl,
          wa_ncl        TYPE ty_ncl,
          it_tnm        TYPE STANDARD TABLE OF ty_tnm,
          wa_tnm        TYPE ty_tnm,
          it_acol       TYPE STANDARD TABLE OF ty_acol,
          wa_acol       TYPE ty_acol,
          it_pepi       TYPE STANDARD TABLE OF ty_pepi,
          wa_pepi       TYPE ty_pepi,
          it_pr         TYPE STANDARD TABLE OF ty_pr,
          wa_pr         TYPE ty_pr,
          it_noom       TYPE STANDARD TABLE OF ty_noom,
          wa_noom       TYPE ty_noom,
          it_nltgt      TYPE STANDARD TABLE OF ty_nltgt,
          wa_nltgt      TYPE ty_nltgt,
          it_jmn        TYPE STANDARD TABLE OF ty_jmn,
          wa_jmn        TYPE ty_jmn,
          it_nsbh       TYPE STANDARD TABLE OF ty_nsbh,
          wa_nsbh       TYPE ty_nsbh,
          it_nn         TYPE STANDARD TABLE OF ty_nn,
          wa_nn         TYPE ty_nn,
          it_ipss       TYPE STANDARD TABLE OF ty_ipss,
          wa_ipss       TYPE ty_ipss,
          it_hfn        TYPE STANDARD TABLE OF ty_hfn,
          wa_hfn        TYPE ty_hfn,
          it_nin        TYPE STANDARD TABLE OF ty_nin,
          wa_nin        TYPE ty_nin,
          it_cban       TYPE STANDARD TABLE OF ty_cban,
          wa_cban       TYPE ty_cban,
          it_abn        TYPE STANDARD TABLE OF ty_abn,
          wa_abn        TYPE ty_abn,
          it_ggbn       TYPE STANDARD TABLE OF ty_ggbn,
          wa_ggbn       TYPE ty_ggbn,
          it_back       TYPE STANDARD TABLE OF ty_back,
          wa_back       TYPE ty_back,
          it_ruen       TYPE STANDARD TABLE OF ty_ruen,
          wa_ruen       TYPE ty_ruen,
          it_luen       TYPE STANDARD TABLE OF ty_luen,
          wa_luen       TYPE ty_luen,
          it_rlen       TYPE STANDARD TABLE OF ty_rlen,
          wa_rlen       TYPE ty_rlen,
          it_llen       TYPE STANDARD TABLE OF ty_llen,
          wa_llen       TYPE ty_llen,
          it_skin_abnrm TYPE STANDARD TABLE OF ty_skin_abnrm,
          wa_skin_abnrm TYPE ty_skin_abnrm.
    DATA: wa_meditem TYPE ty_med_item,
          it_meditem TYPE TABLE OF ty_med_item.
    DATA: wa_medhead TYPE ty_med_head,
          it_medhead TYPE TABLE OF ty_med_head.
    DATA: wa_note TYPE ty_note,
          it_note TYPE TABLE OF ty_note.
    DATA: it_wdwnab    TYPE STANDARD TABLE OF ty_wdwnab,
          wa_wdwnab    TYPE ty_wdwnab,

          it_dcocab    TYPE STANDARD TABLE OF ty_dcocab,
          wa_dcocab    TYPE ty_dcocab,

          it_aaoab     TYPE STANDARD TABLE OF ty_aaoab,
          wa_aaoab     TYPE ty_aaoab,

          it_nclab     TYPE STANDARD TABLE OF ty_nclab,
          wa_nclab     TYPE ty_nclab,

          it_tnmab     TYPE STANDARD TABLE OF ty_tnmab,
          wa_tnmab     TYPE ty_tnmab,

          it_lympab    TYPE STANDARD TABLE OF ty_lympab,
          wa_lympab    TYPE ty_lympab,

          it_acolab    TYPE STANDARD TABLE OF ty_acolab,
          wa_acolab    TYPE ty_acolab,

          it_prab      TYPE STANDARD TABLE OF ty_prab,
          wa_prab      TYPE ty_prab,

          it_nltgtab   TYPE STANDARD TABLE OF ty_nltgtab,
          wa_nltgtab   TYPE ty_nltgtab,

          it_jmnab     TYPE STANDARD TABLE OF ty_jmnab,
          wa_jmnab     TYPE ty_jmnab,
          it_lympvalue TYPE STANDARD TABLE OF ty_lympvalue,
          wa_lympvalue TYPE ty_lympvalue
          .

    TYPES: BEGIN OF ty_derma,
             opd_bill          TYPE string,
             patname           TYPE string,
             uhid              TYPE string,
             gender            TYPE string,
             pat_age           TYPE string,
             payername         TYPE string,
             doc_name          TYPE string,
             bill_date         TYPE string,
             vist_date         TYPE string,
             chief_comp        TYPE string,
             his_prest_illness TYPE string,
             allergy           TYPE string,
             nopain            TYPE string,
             pain              TYPE string,
             pain_score        TYPE string,
             pmd_no            TYPE string,
             pmd_yes           TYPE string,
             past_medi         TYPE string,
             family_hist       TYPE string,
             social_hist       TYPE string,
             current_medi      TYPE string,
             sitting_blood     TYPE string,
             supine_blood      TYPE string,
             pulse_rate        TYPE string,
             respiration       TYPE string,
             temperature       TYPE string,
             height            TYPE string,
             weight            TYPE string,
             rhythm            TYPE string,
             note_d            TYPE string,
             development       TYPE string,
             nutrition         TYPE string,
             others            TYPE string,
             prognosis         TYPE string,
             pdfd              TYPE string,
             inv_plan          TYPE string,
             medi_adv          TYPE string,
             hr_yes            TYPE string,
             hr_no             TYPE string,
             elos              TYPE string,
             signature         TYPE zattach,
             curr_date         TYPE string,
             curr_time         TYPE uzeit,

             rtvs              TYPE STANDARD TABLE OF ty_rtvs WITH NON-UNIQUE DEFAULT KEY,
             wdwn              TYPE STANDARD TABLE OF ty_wdwn WITH NON-UNIQUE DEFAULT KEY,
             wdwnab            TYPE STANDARD TABLE OF ty_wdwnab WITH NON-UNIQUE DEFAULT KEY,

             dcoc              TYPE STANDARD TABLE OF ty_dcoc WITH NON-UNIQUE DEFAULT KEY,
             dcocab            TYPE STANDARD TABLE OF ty_dcocab WITH NON-UNIQUE DEFAULT KEY,

             appa              TYPE STANDARD TABLE OF ty_appa WITH NON-UNIQUE DEFAULT KEY,
             aao               TYPE STANDARD TABLE OF ty_aao WITH NON-UNIQUE DEFAULT KEY,
             aaoab             TYPE STANDARD TABLE OF ty_aaoab WITH NON-UNIQUE DEFAULT KEY,

             ncl               TYPE STANDARD TABLE OF ty_ncl WITH NON-UNIQUE DEFAULT KEY,
             nclab             TYPE STANDARD TABLE OF ty_nclab WITH NON-UNIQUE DEFAULT KEY,

             tnm               TYPE STANDARD TABLE OF ty_tnm WITH NON-UNIQUE DEFAULT KEY,
             tnmab             TYPE STANDARD TABLE OF ty_tnmab WITH NON-UNIQUE DEFAULT KEY,

             lympvalue         TYPE STANDARD TABLE OF ty_lympvalue WITH NON-UNIQUE DEFAULT KEY,
             lympab            TYPE STANDARD TABLE OF ty_lympab WITH NON-UNIQUE DEFAULT KEY,

             acol              TYPE STANDARD TABLE OF ty_acol WITH NON-UNIQUE DEFAULT KEY,
             acolab            TYPE STANDARD TABLE OF ty_acolab WITH NON-UNIQUE DEFAULT KEY,

             pepi              TYPE STANDARD TABLE OF ty_pepi WITH NON-UNIQUE DEFAULT KEY,
             pr                TYPE STANDARD TABLE OF ty_pr WITH NON-UNIQUE DEFAULT KEY,
             prab              TYPE STANDARD TABLE OF ty_prab WITH NON-UNIQUE DEFAULT KEY,

             noom              TYPE STANDARD TABLE OF ty_noom WITH NON-UNIQUE DEFAULT KEY,
             nltgt             TYPE STANDARD TABLE OF ty_nltgt WITH NON-UNIQUE DEFAULT KEY,
             nltgtab           TYPE STANDARD TABLE OF ty_nltgtab WITH NON-UNIQUE DEFAULT KEY,

             jmn               TYPE STANDARD TABLE OF ty_jmn WITH NON-UNIQUE DEFAULT KEY,
             jmnab             TYPE STANDARD TABLE OF ty_jmnab WITH NON-UNIQUE DEFAULT KEY,
             nsbh              TYPE STANDARD TABLE OF ty_nsbh WITH NON-UNIQUE DEFAULT KEY,
             nn                TYPE STANDARD TABLE OF ty_nn WITH NON-UNIQUE DEFAULT KEY,
             ipss              TYPE STANDARD TABLE OF ty_ipss WITH NON-UNIQUE DEFAULT KEY,
             hfn               TYPE STANDARD TABLE OF ty_hfn WITH NON-UNIQUE DEFAULT KEY,
             nin               TYPE STANDARD TABLE OF ty_nin WITH NON-UNIQUE DEFAULT KEY,
             cban              TYPE STANDARD TABLE OF ty_cban WITH NON-UNIQUE DEFAULT KEY,
             abn               TYPE STANDARD TABLE OF ty_abn WITH NON-UNIQUE DEFAULT KEY,
             ggbn              TYPE STANDARD TABLE OF ty_ggbn WITH NON-UNIQUE DEFAULT KEY,
             back              TYPE STANDARD TABLE OF ty_back WITH NON-UNIQUE DEFAULT KEY,
             ruen              TYPE STANDARD TABLE OF ty_ruen WITH NON-UNIQUE DEFAULT KEY,
             luen              TYPE STANDARD TABLE OF ty_luen WITH NON-UNIQUE DEFAULT KEY,
             rlen              TYPE STANDARD TABLE OF ty_rlen WITH NON-UNIQUE DEFAULT KEY,
             llen              TYPE STANDARD TABLE OF ty_llen WITH NON-UNIQUE DEFAULT KEY,

             skin_abnrm        TYPE STANDARD TABLE OF ty_skin_abnrm WITH NON-UNIQUE DEFAULT KEY,

             med_head          TYPE STANDARD TABLE OF ty_med_head WITH NON-UNIQUE DEFAULT KEY,
             med_item          TYPE STANDARD TABLE OF ty_med_item WITH NON-UNIQUE DEFAULT KEY,
             note              TYPE STANDARD TABLE OF ty_note WITH NON-UNIQUE DEFAULT KEY,
             remarks           TYPE string,
             ifother           TYPE string,
             docname2          TYPE string,
             doc_degree        TYPE string,
             doc_reg           TYPE string,
             follow_date       TYPE string,

           END OF ty_derma.

    DATA: wa_final TYPE ty_derma.

    DATA(sys_date) = cl_abap_context_info=>get_system_date( ).
    TRY.
        DATA(time_zone) = cl_abap_context_info=>get_user_time_zone( ).
      CATCH cx_abap_context_info_error.
        "handle exception
    ENDTRY.
    GET TIME STAMP FIELD DATA(systime).
    CONVERT TIME STAMP systime TIME ZONE time_zone INTO TIME DATA(systime_local).

    READ ENTITIES OF zopd_i_dermatology IN LOCAL MODE
    ENTITY zopd_i_dermatology
    ALL FIELDS
    WITH CORRESPONDING #(  keys )
    RESULT DATA(lt_dermatology_pdf).

    READ ENTITIES OF zopd_i_dermatology IN LOCAL MODE  "Added by Ajith
    ENTITY zopd_i_dermatology BY \_med ALL FIELDS WITH
    CORRESPONDING #( keys )
    RESULT DATA(it_dermatology_med).

*  Start changes by Ishani Jana

    IF lt_dermatology_pdf IS NOT INITIAL.

      " Get patient registration details
      SELECT
        FROM zpatient_reg
      FIELDS customerid,
             zloc_detl
     FOR ALL ENTRIES IN @lt_dermatology_pdf
       WHERE customerid = @lt_dermatology_pdf-patientid
        INTO TABLE @DATA(lt_patient_reg).

    ENDIF.

* End changes by Ishani Jana

    LOOP AT lt_dermatology_pdf INTO DATA(wa_dermatology).

      SELECT SINGLE * FROM zdermatology WHERE zuuid EQ @wa_dermatology-zuuid INTO @DATA(temp_endocri).
      IF sy-subrc EQ 0.

        wa_final-opd_bill         = wa_dermatology-opd_bill.
*        wa_final-patname          = wa_dermatology-patientname.
        wa_final-uhid             = wa_dermatology-patientid.
        wa_final-gender           = wa_dermatology-gender.
        SELECT SINGLE * FROM zpatient_reg WHERE zpatient_id = @wa_dermatology-patientid INTO @DATA(wa_patient).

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
        wa_final-payername        = wa_dermatology-payername.

        SELECT SINGLE * FROM zopd_bill WHERE opd_bill EQ @wa_dermatology-opd_bill INTO @DATA(ls_opd_bill).
        SELECT SINGLE * FROM zclinic_book WHERE opd_id EQ @wa_dermatology-opd_bill INTO @DATA(ls_opd_it).
        wa_final-doc_name = ls_opd_it-docname.
        wa_final-bill_date = ls_opd_bill-zdate.
        wa_final-vist_date = ls_opd_bill-zdate.
        wa_final-chief_comp       = wa_dermatology-zchief_comp.
        wa_final-his_prest_illness = wa_dermatology-zhist_prst_ill.
        wa_final-allergy = wa_dermatology-zallregy_pro.

        IF wa_dermatology-zpain_scrn EQ 'YES'.
          wa_final-nopain = '0'.
          wa_final-pain = '1'.
        ELSEIF wa_dermatology-zpain_scrn EQ 'NO'.
          wa_final-nopain = '1'.
          wa_final-pain = '0'.
        ENDIF.
        wa_final-pain_score       = wa_dermatology-zpain_score.

        IF wa_dermatology-zpain_mngt EQ 'YES'.
          wa_final-pmd_yes = '1'.
          wa_final-pmd_no = '0'.
        ELSEIF wa_dermatology-zpain_mngt EQ 'NO'.
          wa_final-pmd_yes = '0'.
          wa_final-pmd_no = '1'.
        ENDIF.

        wa_final-past_medi        = wa_dermatology-zpast_med_hist.
        wa_final-family_hist      = wa_dermatology-zfamily_hist.
        wa_final-social_hist      = wa_dermatology-zsocial_hist.
        wa_final-current_medi     = wa_dermatology-zcurr_medi.
        wa_final-sitting_blood    = wa_dermatology-zphy_sbp.
        wa_final-supine_blood     = wa_dermatology-zphy_subp.
        wa_final-pulse_rate       = wa_dermatology-zphy_prr.
        wa_final-respiration      = wa_dermatology-zphy_res.
        wa_final-temperature      = wa_dermatology-zphy_temp.
        wa_final-height           = wa_dermatology-zphy_ht.
        wa_final-weight           = wa_dermatology-zphy_wt.
        wa_final-rhythm           = wa_dermatology-zphy_rhy.
        wa_final-note_d           = wa_dermatology-zphy_note.
        wa_final-development      = wa_dermatology-zgap_deve.
        wa_final-nutrition        = wa_dermatology-zgap_nutri.
        wa_final-others           = wa_dermatology-zgap_others.
        wa_final-prognosis        = wa_dermatology-zgap_prg.

        wa_wdwnab-cons_abnrmfnd     = wa_dermatology-zcons_abnrmfnd.
        wa_dcocab-extream_abnrmfnd  = wa_dermatology-zextre_abnrmfnd.
        wa_aaoab-neu_abnrmfnd       = wa_dermatology-zneu_abnrmfnd.
        wa_nclab-eye_abnrmfnd       = wa_dermatology-zeye_abnrmfnd.
        wa_tnmab-neck_abnrmfnd      = wa_dermatology-zneck_abnrmfnd.
        wa_lympab-lym_abnrmfnd      = wa_dermatology-zlym_abnrmfnd.
        wa_acolab-gastro_abnrmfnd   = wa_dermatology-zgastro_abnrmfnd.
        wa_nltgtab-ear_abnrmfnd     = wa_dermatology-zear_abnrmfnd.
        wa_jmnab-muscu_abnrmfnd     = wa_dermatology-zmuscu_abnrmfnd.
        wa_prab-cardio_abnrmfnd     = wa_dermatology-zcard_abnrmfnd.

        wa_final-pdfd             = wa_dermatology-zpro_dia.
        wa_final-inv_plan         = wa_dermatology-ztreat_inv_pln.
        wa_final-medi_adv         = wa_dermatology-ztreat_mlt.

        APPEND    wa_wdwnab   TO  it_wdwnab .
        APPEND    wa_dcocab   TO  it_dcocab .
        APPEND    wa_aaoab   TO   it_aaoab  .
        APPEND    wa_nclab   TO   it_nclab  .
        APPEND    wa_tnmab   TO   it_tnmab  .
        APPEND    wa_lympab   TO  it_lympab .
        APPEND    wa_acolab   TO  it_acolab .
        APPEND    wa_nltgtab  TO  it_nltgtab.
        APPEND    wa_jmnab   TO   it_jmnab  .
        APPEND    wa_prab   TO    it_prab   .

        IF wa_dermatology-ztreat_hosp EQ 'Yes'.
          wa_final-hr_no = '0'.
          wa_final-hr_yes = '1'.
        ELSEIF wa_dermatology-ztreat_hosp EQ 'No'.
          wa_final-hr_no = '1'.
          wa_final-hr_yes = '0'.
        ENDIF.
        wa_final-remarks          = wa_dermatology-remarks.
        wa_final-ifother         = wa_dermatology-ifother.
        wa_final-follow_date         = wa_dermatology-followdate.
        wa_final-elos             = wa_dermatology-ztreat_extm_len.
        wa_final-curr_date        = sys_date.
        wa_final-curr_time        = systime_local.



*        SELECT SINGLE attachment FROM zdoctor_sign WHERE doctoruserid = @wa_dermatology-zcreatedby INTO @wa_final-signature.

        DATA docid TYPE zdoc_visit_id.  "Added by AJITH
        SELECT SINGLE * FROM zdoctor_sign WHERE doctoruserid = @wa_dermatology-zcreatedby INTO @DATA(doc_detils).
        docid = doc_detils-doctorid.
        DATA(lv_doc_id) = |{ docid ALPHA = IN }|.
        SELECT SINGLE * FROM zvh_doctors WHERE doctorid = @lv_doc_id
        INTO @DATA(ls_doctor).
        wa_final-doc_degree    = ls_doctor-doctordegree.
        wa_final-doc_reg = ls_doctor-doctorreg.
        wa_final-docname2  = ls_doctor-doctorname.

        wa_final-signature  = doc_detils-attachment.

        IF wa_dermatology-zlym_neck EQ 'YES'.
          wa_lympvalue-neck_yes = '1'.
        ELSEIF wa_dermatology-zlym_neck EQ 'NO'.
          wa_lympvalue-neck_yes = '0'.
        ENDIF.

        IF wa_dermatology-zlym_axillae EQ 'YES'.
          wa_lympvalue-axillae_yes = '1'.
        ELSEIF wa_dermatology-zlym_axillae EQ 'NO'.
          wa_lympvalue-axillae_yes = '0'.
        ENDIF.

        IF wa_dermatology-zlym_groin EQ 'YES'.
          wa_lympvalue-groin_yes = '1'.
        ELSEIF wa_dermatology-zlym_groin EQ 'NO'.
          wa_lympvalue-groin_yes = '0'.
        ENDIF.
        APPEND wa_lympvalue TO it_lympvalue.

        IF wa_dermatology-zrtvs EQ 'YES'.
          wa_rtvs-rtvs_nrm = 'Yes'.
          wa_rtvs-rtvs_abnrm = 'No'.
        ELSEIF wa_dermatology-zrtvs EQ 'NO'.
          wa_rtvs-rtvs_nrm = 'No'.
          wa_rtvs-rtvs_abnrm = 'Yes'.
        ENDIF.

        IF wa_dermatology-zwdwn EQ 'YES'.
          wa_wdwn-wdwn_nrm = 'Yes'.
          wa_wdwn-wdwn_abnrm = 'No'.
        ELSEIF wa_dermatology-zwdwn EQ 'NO'.
          wa_wdwn-wdwn_nrm = 'No'.
          wa_wdwn-wdwn_abnrm = 'Yes'.
        ENDIF.

        IF wa_dermatology-zdcoc EQ 'YES'.
          wa_dcoc-dcoc_nrm = 'Yes'.
          wa_dcoc-dcoc_abnrm = 'No'.
        ELSEIF wa_dermatology-zdcoc EQ 'NO'.
          wa_dcoc-dcoc_nrm = 'No'.
          wa_dcoc-dcoc_abnrm = 'Yes'.

        ENDIF.

        IF wa_dermatology-zappa EQ 'YES'.
          wa_appa-appa_nrm = 'Yes'.
          wa_appa-appa_abnrm = 'No'.
        ELSEIF wa_dermatology-zappa EQ 'NO'.
          wa_appa-appa_nrm = 'No'.
          wa_appa-appa_abnrm = 'Yes'.
        ENDIF.

        IF wa_dermatology-zaao EQ 'YES'.
          wa_aao-aao_nrm = 'Yes'.
          wa_aao-aao_abnrm = 'No'.
        ELSEIF wa_dermatology-zaao EQ 'NO'.
          wa_aao-aao_nrm = 'No'.
          wa_aao-aao_abnrm = 'Yes'.
        ENDIF.

        IF wa_dermatology-ncal EQ 'YES'.
          wa_ncl-ncl_nrm = 'Yes'.
          wa_ncl-ncl_abnrm = 'No'.
        ELSEIF wa_dermatology-ncal EQ 'NO'.
          wa_ncl-ncl_nrm = 'No'.
          wa_ncl-ncl_abnrm = 'Yes'.
        ENDIF.

        IF wa_dermatology-ztnom EQ 'YES'.
          wa_tnm-tnm_nrm = 'Yes'.
          wa_tnm-tnm_abnrm = 'No'.
        ELSEIF wa_dermatology-ztnom EQ 'NO'.
          wa_tnm-tnm_nrm = 'No'.
          wa_tnm-tnm_abnrm = 'Yes'.
        ENDIF.

        IF wa_dermatology-zacol EQ 'YES'.
          wa_acol-acol_nrm = 'Yes'.
          wa_acol-acol_abnrm = 'No'.
        ELSEIF wa_dermatology-zacol EQ 'NO'.
          wa_acol-acol_nrm = 'No'.
          wa_acol-acol_abnrm = 'Yes'.
        ENDIF.

        IF wa_dermatology-zpepi EQ 'YES'.
          wa_pepi-pepi_nrm = 'Yes'.
          wa_pepi-pepi_abnrm = 'No'.
        ELSEIF wa_dermatology-zpepi EQ 'NO'.
          wa_pepi-pepi_nrm = 'No'.
          wa_pepi-pepi_abnrm = 'Yes'.
        ENDIF.

        IF wa_dermatology-zpr EQ 'YES'.
          wa_pr-pr_nrm = 'Yes'.
          wa_pr-pr_abnrm = 'No'.
        ELSEIF wa_dermatology-zpr EQ 'NO'.
          wa_pr-pr_nrm = 'No'.
          wa_pr-pr_abnrm = 'Yes'.
        ENDIF.

        IF wa_dermatology-znoom EQ 'YES'.
          wa_noom-noom_nrm = 'Yes'.
          wa_noom-noom_abnrm = 'No'.
        ELSEIF wa_dermatology-znoom EQ 'NO'.
          wa_noom-noom_nrm = 'No'.
          wa_noom-noom_abnrm = 'Yes'.
        ENDIF.

        IF wa_dermatology-znltgt EQ 'YES'.
          wa_nltgt-nltgt_nrm = 'Yes'.
          wa_nltgt-nltgt_abnrm = 'No'.
        ELSEIF wa_dermatology-znltgt EQ 'NO'.
          wa_nltgt-nltgt_nrm = 'No'.
          wa_nltgt-nltgt_abnrm = 'Yes'.
        ENDIF.

        IF wa_dermatology-zjmn EQ 'YES'.
          wa_jmn-jmn_nrm = 'Yes'.
          wa_jmn-jmn_abnrm = 'No'.
        ELSEIF wa_dermatology-zjmn EQ 'NO'.
          wa_jmn-jmn_nrm = 'No'.
          wa_jmn-jmn_abnrm = 'Yes'.
        ENDIF.

        IF wa_dermatology-znsbh EQ 'YES'.
          wa_nsbh-nsbh_nrm = 'Yes'.
          wa_nsbh-nsbh_abnrm = 'No'.
        ELSEIF wa_dermatology-znsbh EQ 'NO'.
          wa_nsbh-nsbh_nrm = 'No'.
          wa_nsbh-nsbh_abnrm = 'Yes'.
        ENDIF.

        IF wa_dermatology-znn EQ 'YES'.
          wa_nn-nn_nrm = 'Yes'.
          wa_nn-nn_abnrm = 'No'.
        ELSEIF wa_dermatology-znn EQ 'NO'.
          wa_nn-nn_nrm = 'No'.
          wa_nn-nn_abnrm = 'Yes'.
        ENDIF.

        IF wa_dermatology-zipsst EQ 'YES'.
          wa_ipss-ipss_nrm = 'Yes'.
          wa_ipss-ipss_abnrm = 'No'.
        ELSEIF wa_dermatology-zipsst EQ 'NO'.
          wa_ipss-ipss_nrm = 'No'.
          wa_ipss-ipss_abnrm = 'Yes'.
        ENDIF.

        IF wa_dermatology-zhfan EQ 'YES'.
          wa_hfn-hfn_nrm = 'Yes'.
          wa_hfn-hfn_abnrm = 'No'.
        ELSEIF wa_dermatology-zhfan EQ 'NO'.
          wa_hfn-hfn_nrm = 'No'.
          wa_hfn-hfn_abnrm = 'Yes'.
        ENDIF.

        IF wa_dermatology-znin EQ 'YES'.
          wa_nin-nin_nrm = 'Yes'.
          wa_nin-nin_abnrm = 'No'.
        ELSEIF wa_dermatology-znin EQ 'NO'.
          wa_nin-nin_nrm = 'No'.
          wa_nin-nin_abnrm = 'Yes'.
        ENDIF.

        IF wa_dermatology-zcbaan EQ 'YES'.
          wa_cban-cban_nrm = 'Yes'.
          wa_cban-cban_abnrm = 'No'.
        ELSEIF wa_dermatology-zcbaan EQ 'NO'.
          wa_cban-cban_nrm = 'No'.
          wa_cban-cban_abnrm = 'Yes'.
        ENDIF.

        IF wa_dermatology-zabn EQ 'YES'.
          wa_abn-abn_nrm = 'Yes'.
          wa_abn-abn_abnrm = 'No'.
        ELSEIF wa_dermatology-zabn EQ 'NO'.
          wa_abn-abn_nrm = 'No'.
          wa_abn-abn_abnrm = 'Yes'.
        ENDIF.

        IF wa_dermatology-zggban EQ 'YES'.
          wa_ggbn-ggbn_nrm = 'Yes'.
          wa_ggbn-ggbn_abnrm = 'No'.
        ELSEIF wa_dermatology-zggban EQ 'NO'.
          wa_ggbn-ggbn_nrm = 'No'.
          wa_ggbn-ggbn_abnrm = 'Yes'.
        ENDIF.

        IF wa_dermatology-zbin EQ 'YES'.
          wa_back-bin_nrm = 'Yes'.
          wa_back-bin_abnrm = 'No'.
        ELSEIF wa_dermatology-zbin EQ 'NO'.
          wa_back-bin_nrm = 'No'.
          wa_back-bin_abnrm = 'Yes'.
        ENDIF.

        IF wa_dermatology-zruein EQ 'YES'.
          wa_ruen-ruen_nrm = 'Yes'.
          wa_ruen-ruen_abnrm = 'No'.
        ELSEIF wa_dermatology-zruein EQ 'NO'.
          wa_ruen-ruen_nrm = 'No'.
          wa_ruen-ruen_abnrm = 'Yes'.
        ENDIF.

        IF wa_dermatology-zluein EQ 'YES'.
          wa_luen-luen_nrm = 'Yes'.
          wa_luen-luen_abnrm = 'No'.
        ELSEIF wa_dermatology-zluein EQ 'NO'.
          wa_luen-luen_nrm = 'No'.
          wa_luen-luen_abnrm = 'Yes'.
        ENDIF.

        IF wa_dermatology-zrlein EQ 'YES'.
          wa_rlen-rlen_nrm = 'Yes'.
          wa_rlen-rlen_abnrm = 'No'.
        ELSEIF wa_dermatology-zrlein EQ 'NO'.
          wa_rlen-rlen_nrm = 'No'.
          wa_rlen-rlen_abnrm = 'Yes'.
        ENDIF.

        IF wa_dermatology-zllein EQ 'YES'.
          wa_llen-llen_nrm = 'Yes'.
          wa_llen-llen_abnrm = 'No'.
        ELSEIF wa_dermatology-zllein EQ 'NO'.
          wa_llen-llen_nrm = 'No'.
          wa_llen-llen_abnrm = 'Yes'.
        ENDIF.

        IF wa_dermatology-zskin_abnrmfnd IS NOT INITIAL.
          wa_skin_abnrm-skin_abnrmfnd = wa_dermatology-zskin_abnrmfnd.
        ENDIF.

        SORT : it_dermatology_med BY slno ASCENDING.
        DATA(note_flag) = 1.
        LOOP AT it_dermatology_med ASSIGNING FIELD-SYMBOL(<fs_med_pdf>).
          wa_medhead-med_head_name   = 'Medicine Name'.
          wa_medhead-med_head_rout   = 'Route'.
          wa_medhead-med_head_fre    = 'Dosage'.
          wa_medhead-med_head_valu   = 'Value'.
          wa_medhead-med_head_dur    = 'Duration'.
          wa_medhead-med_head_when   = 'When'.
          wa_meditem-med_name  =       <fs_med_pdf>-medcinname.
          wa_meditem-med_when  =       <fs_med_pdf>-zwhen .
          wa_meditem-med_route =      <fs_med_pdf>-route.
          wa_meditem-med_valu  =       <fs_med_pdf>-value .
          wa_meditem-med_dur   =       <fs_med_pdf>-duration .
          wa_meditem-med_fre   =       <fs_med_pdf>-dosage .
          IF <fs_med_pdf>-note IS NOT INITIAL.
            IF note_flag = 1.
              wa_note-notetxt = 'NOTE :'.
              note_flag += 1.
            ENDIF.
            CONCATENATE <fs_med_pdf>-medcinname ':' <fs_med_pdf>-note INTO wa_note-notevalue SEPARATED BY space.
            APPEND wa_note TO it_note.
            CLEAR:  wa_note.
          ENDIF.

          APPEND wa_meditem TO it_meditem.
          CLEAR : wa_meditem .
        ENDLOOP.

        APPEND wa_medhead TO it_medhead.
        CLEAR: wa_medhead.



        APPEND wa_rtvs TO it_rtvs.
        CLEAR: wa_rtvs.
        APPEND wa_wdwn TO it_wdwn.
        CLEAR: wa_wdwn.
        APPEND wa_dcoc TO it_dcoc.
        CLEAR: wa_dcoc.
        APPEND wa_appa TO it_appa.
        CLEAR: wa_appa.
        APPEND wa_aao TO it_aao.
        CLEAR: wa_aao.
        APPEND wa_ncl TO it_ncl.
        CLEAR: wa_ncl.
        APPEND wa_tnm TO it_tnm.
        CLEAR: wa_tnm.
        APPEND wa_acol TO it_acol.
        CLEAR: wa_acol.
        APPEND wa_pepi TO it_pepi.
        CLEAR: wa_pepi.
        APPEND wa_pr TO it_pr.
        CLEAR: wa_pr.
        APPEND wa_noom TO it_noom.
        CLEAR: wa_noom.
        APPEND wa_nltgt TO it_nltgt.
        CLEAR: wa_nltgt.
        APPEND wa_jmn TO it_jmn.
        CLEAR: wa_jmn.
        APPEND wa_nsbh TO it_nsbh.
        CLEAR: wa_nsbh.
        APPEND wa_nn TO it_nn.
        CLEAR: wa_nn.
        APPEND wa_ipss TO it_ipss.
        CLEAR: wa_ipss.
        APPEND wa_hfn TO it_hfn.
        CLEAR: wa_hfn.
        APPEND wa_nin TO it_nin.
        CLEAR: wa_nin.
        APPEND wa_cban TO it_cban.
        CLEAR: wa_cban.
        APPEND wa_abn TO it_abn.
        CLEAR: wa_abn.
        APPEND wa_ggbn TO it_ggbn.
        CLEAR: wa_ggbn.
        APPEND wa_back TO it_back.
        CLEAR: wa_back.
        APPEND wa_ruen TO it_ruen.
        CLEAR: wa_ruen.
        APPEND wa_luen TO it_luen.
        CLEAR: wa_luen.
        APPEND wa_rlen TO it_rlen.
        CLEAR: wa_rlen.
        APPEND wa_llen TO it_llen.
        CLEAR: wa_llen.
        APPEND wa_skin_abnrm TO it_skin_abnrm.
        CLEAR: wa_skin_abnrm.


        MOVE-CORRESPONDING it_rtvs TO wa_final-rtvs.
        MOVE-CORRESPONDING it_wdwn TO wa_final-wdwn.
        MOVE-CORRESPONDING it_dcoc TO wa_final-dcoc.
        MOVE-CORRESPONDING it_appa TO wa_final-appa.
        MOVE-CORRESPONDING it_aao TO wa_final-aao.
        MOVE-CORRESPONDING it_ncl TO wa_final-ncl.
        MOVE-CORRESPONDING it_tnm TO wa_final-tnm.
        MOVE-CORRESPONDING it_acol TO wa_final-acol.
        MOVE-CORRESPONDING it_pepi TO wa_final-pepi.
        MOVE-CORRESPONDING it_pr TO wa_final-pr.
        MOVE-CORRESPONDING it_noom TO wa_final-noom.
        MOVE-CORRESPONDING it_nltgt TO wa_final-nltgt.
        MOVE-CORRESPONDING it_jmn TO wa_final-jmn.
        MOVE-CORRESPONDING it_nsbh TO wa_final-nsbh.
        MOVE-CORRESPONDING it_nn TO wa_final-nn.
        MOVE-CORRESPONDING it_ipss TO wa_final-ipss.
        MOVE-CORRESPONDING it_hfn TO wa_final-hfn.
        MOVE-CORRESPONDING it_nin TO wa_final-nin.
        MOVE-CORRESPONDING it_cban TO wa_final-cban.
        MOVE-CORRESPONDING it_abn TO wa_final-abn.
        MOVE-CORRESPONDING it_ggbn TO wa_final-ggbn.
        MOVE-CORRESPONDING it_back TO wa_final-back.
        MOVE-CORRESPONDING it_ruen TO wa_final-ruen.
        MOVE-CORRESPONDING it_luen TO wa_final-luen.
        MOVE-CORRESPONDING it_rlen TO wa_final-rlen.
        MOVE-CORRESPONDING it_llen TO wa_final-llen.
        MOVE-CORRESPONDING it_skin_abnrm TO wa_final-skin_abnrm.
        MOVE-CORRESPONDING it_wdwnab   TO wa_final-wdwnab  .
        MOVE-CORRESPONDING it_dcocab   TO wa_final-dcocab  .
        MOVE-CORRESPONDING it_aaoab    TO wa_final-aaoab   .
        MOVE-CORRESPONDING it_nclab    TO wa_final-nclab   .
        MOVE-CORRESPONDING it_tnmab    TO wa_final-tnmab   .
        MOVE-CORRESPONDING it_lympab   TO wa_final-lympab  .
        MOVE-CORRESPONDING it_acolab   TO wa_final-acolab  .
        MOVE-CORRESPONDING it_nltgtab  TO wa_final-nltgtab .
        MOVE-CORRESPONDING it_jmnab    TO wa_final-jmnab   .
        MOVE-CORRESPONDING it_prab     TO wa_final-prab    .
        MOVE-CORRESPONDING it_lympvalue TO wa_final-lympvalue.
        MOVE-CORRESPONDING it_meditem TO wa_final-med_item.
        MOVE-CORRESPONDING it_medhead TO wa_final-med_head .
        MOVE-CORRESPONDING it_note TO wa_final-note.

        DATA(lo_xml_conv) = cl_sxml_string_writer=>create( type = if_sxml=>co_xt_xml10 ).
        CALL TRANSFORMATION zopd_dermatology_trans SOURCE root = wa_final  RESULT XML lo_xml_conv.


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

        " Read location details of patient
        DATA(lv_loc_detl) = VALUE #( lt_patient_reg[ customerid = wa_dermatology-patientid ]-zloc_detl OPTIONAL ).

        " Prepare form name based on location
        DATA(lv_form_name) = COND string( WHEN lv_loc_detl = 'KOLKATA'
                                           THEN 'dermatology_V2'
                                          WHEN lv_loc_detl = 'SILIGURI'
                                           THEN 'ZSL_DERMATOLOGY' ).

        " Dynamically construct the endpoint string (Note the shorter URL path here)
        DATA(lv_endpoint1) = |https://adsrestapi-formsprocessing.cfapps.us10.hana.ondemand.com/v1/forms/{ lv_form_name }|.

* End Changes by Ishani Jana

        TRY.

            " Create HTTP destination by URL; API end point for API sandbox
            DATA(lo_http_destination2_rcpt) =
            cl_http_destination_provider=>create_by_url( lv_endpoint1 ).           " Added by Ishani Jana
            " 'https://adsrestapi-formsprocessing.cfapps.us10.hana.ondemand.com/v1/forms/dermatology_V2'

            CLEAR lv_endpoint1.

            " Create HTTP client by destination
            DATA(lo_web_http_client2_rcpt) = cl_web_http_client_manager=>create_by_http_destination( lo_http_destination2_rcpt ) .

            " Adding headers
            DATA(lo_web_http_request2_rcpt) = lo_web_http_client2_rcpt->get_http_request( ).

            lo_web_http_request2_rcpt->set_header_fields( VALUE #( (  name  = if_web_http_header=>authorization
                                                                      value = bearer_token_rcpt )
                                                                   (  name  = 'TPUSER'
                                                                      value = 'sb-b924b7f4-d854-4c1d-b702-76fa16f90314!b303703|ads-xsappname!b65488' )
                                                                   (  name  = 'TPPASSWORD'
                                                                      value = '067e266a-f22d-406e-966d-d68bff442dc7$e52Zq91IbnUxtS9FfyHGWrGp1Ma1gpL9fjvR5Co_7o8=' )
                                                                   (  name  = 'DataServiceVersion'
                                                                      value = '2.0' )
                                                                   (  name  = if_web_http_header=>accept
                                                                      value = 'application/json' ) ) ).

            " Set request method and execute request
            DATA(lo_web_http_response2_rcpt) = lo_web_http_client2_rcpt->execute( if_web_http_client=>get ).
            DATA(lv_response2_rcpt)          = lo_web_http_response2_rcpt->get_text( ).

            DATA lr_data_rcpt TYPE REF TO data.

            lr_data_rcpt = /ui2/cl_json=>generate( json        = lv_response2_rcpt
                                                   pretty_name = /ui2/cl_json=>pretty_mode-camel_case ).

            IF lr_data_rcpt IS BOUND.

              ASSIGN lr_data_rcpt->* TO FIELD-SYMBOL(<data_rcpt>).

              __json2abap(
                EXPORTING
                  ir_input_data = <data_rcpt>
                CHANGING
                  cr_abap_data  = rs_form ).

            ENDIF.

          CATCH cx_http_dest_provider_error cx_web_http_client_error cx_web_message_error.
            "error handling
        ENDTRY.

        TRY.

            DATA(lv_endpoint2) = |https://adsrestapi-formsprocessing.cfapps.us10.hana.ondemand.com/v1/forms/{ lv_form_name }/templates/{ lv_form_name }|.   " Added by Ishani Jana
            " Create HTTP destination by URL; API endpoint for API sandbox
            DATA(lo_http_destination3_rcpt) =
            cl_http_destination_provider=>create_by_url( lv_endpoint2 ).                " Added by Ishani Jana
            " 'https://adsrestapi-formsprocessing.cfapps.us10.hana.ondemand.com/v1/forms/dermatology_V2/templates/dermatology_V2'

            CLEAR lv_endpoint2.


            " Create HTTP client by destination
            DATA(lo_web_http_client3_rcpt) = cl_web_http_client_manager=>create_by_http_destination( lo_http_destination3_rcpt ) .

            " Adding headers
            DATA(lo_web_http_request3_rcpt) = lo_web_http_client3_rcpt->get_http_request( ).

            lo_web_http_request3_rcpt->set_header_fields( VALUE #( (  name  = 'Authorization'
                                                                      value = bearer_token_rcpt )
                                                                   (  name  = 'TPUSER'
                                                                      value = 'sb-b924b7f4-d854-4c1d-b702-76fa16f90314!b303703|ads-xsappname!b65488' )
                                                                   (  name  = 'TPPASSWORD'
                                                                      value = '067e266a-f22d-406e-966d-d68bff442dc7$e52Zq91IbnUxtS9FfyHGWrGp1Ma1gpL9fjvR5Co_7o8=' )
                                                                   (  name  = 'DataServiceVersion'
                                                                      value = '2.0' )
                                                                   (  name  = 'Accept'
                                                                      value = 'application/json' )
                                                                   (  name  = 'Content-Type'
                                                                      value = 'application/json' ) ) ).

            TRY.
              lo_web_http_request3_rcpt->set_text( '{"changeNotAllowed":false,"embedFont":0,"formLocale":"en_US","printQueue":"PRINT_QUEUE","formType":"print","printNotAllowed":false,"taggedPdf":1,"xdpTemplate":"YY1_ZPHARMACY_SALE/YY1_ZPHARMACY_SALE"}' ).

              CATCH  cx_web_message_error   INTO DATA(lx_msg_error_rcpt).

            ENDTRY.

            " Set request method and execute request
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

        lr_data2_rcpt = /ui2/cl_json=>generate( json        = lv_response3_rcpt
                                                pretty_name = /ui2/cl_json=>pretty_mode-camel_case ).

        IF lr_data2_rcpt IS BOUND.

          ASSIGN lr_data2_rcpt->* TO FIELD-SYMBOL(<data2_rcpt>).

          __json2abap(
            EXPORTING
              ir_input_data = <data2_rcpt>
            CHANGING
              cr_abap_data  = rs_template ).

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
                trace_level     = 2      " Use 0 in production environment
                )
              IMPORTING
                ev_trace_string = DATA(lv_trace)
                ev_pdf          = DATA(lv_pdf)
            ).

          CATCH cx_fp_ads_util.
            "handle exception
        ENDTRY.

        wa_dermatology-derma_attachment = lv_pdf.
        wa_dermatology-derma_mimetype   = 'APPLICATION/PDF'.

        CONCATENATE wa_dermatology-opd_bill '.PDF' INTO wa_dermatology-derma_filename.

        MODIFY lt_dermatology_pdf FROM wa_dermatology TRANSPORTING derma_attachment derma_mimetype derma_filename WHERE zuuid EQ wa_dermatology-zuuid.

        MODIFY ENTITIES OF zopd_i_dermatology
        IN LOCAL MODE
        ENTITY zopd_i_dermatology
        UPDATE FIELDS ( derma_attachment
                        derma_mimetype
                        derma_filename )
        WITH CORRESPONDING #( lt_dermatology_pdf )
        REPORTED DATA(report_pdf)
        FAILED DATA(failed_pdf).

      ELSE.

        DATA reported_patient LIKE LINE OF reported-zopd_i_dermatology.

        reported_patient-%msg = new_message_with_text( severity = if_abap_behv_message=>severity-error
                                                       text     = |Please Save The Data First| ).
*        REPORTED_PHAR_BILL_LI-%MSG = conv c( 'test |{ component_permission_request-name }|').

        APPEND reported_patient  TO reported-zopd_i_dermatology.

      ENDIF.

    ENDLOOP.

    FREE lt_patient_reg.            " Added by Ishani Jana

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

    READ ENTITIES OF zopd_i_dermatology IN LOCAL MODE
       ENTITY zopd_i_dermatology ALL FIELDS WITH
       CORRESPONDING #( keys ) RESULT DATA(it_derma).
    LOOP AT it_derma INTO DATA(wa_derma).


      SELECT SINGLE * FROM zopd_nurse_presc WHERE opdbill = @wa_derma-opd_bill INTO @DATA(ls_nur_detl).

      MODIFY ENTITIES OF zopd_i_dermatology IN LOCAL MODE
      ENTITY zopd_i_dermatology
      UPDATE FIELDS ( zphy_sbp zphy_subp zphy_prr zphy_res zphy_temp zphy_ht zphy_wt  )
      WITH VALUE #( ( %key = wa_derma-%key
                      %is_draft = wa_derma-%is_draft

                      zphy_subp          =  ls_nur_detl-bodypres
                      zphy_temp          =  ls_nur_detl-bodytemp
                      zphy_res           =  ls_nur_detl-resprate
                      zphy_ht            =  ls_nur_detl-height
                      zphy_wt            =  ls_nur_detl-weight
                      zphy_prr           = ls_nur_detl-pulse
*                      phy_pulse        =  ls_nur_detl-pulse
*                      phy_rhythm       =  ls_nur_detl-resprate
                  %control  = VALUE #(

                      zphy_subp           = if_abap_behv=>mk-on
                      zphy_temp           = if_abap_behv=>mk-on
                      zphy_res            = if_abap_behv=>mk-on
                      zphy_ht             = if_abap_behv=>mk-on
                      zphy_wt             = if_abap_behv=>mk-on
                      zphy_prr            = if_abap_behv=>mk-on

*                      phypulse        = if_abap_behv=>m7

                       ) ) ).
    ENDLOOP.

  ENDMETHOD.

  METHOD get_global_authorizations.

    TRY.
        DATA(lv_user_bp) = cl_abap_context_info=>get_user_business_partner_id( ).
      CATCH cx_abap_context_info_error.
        ""handle exception
    ENDTRY.
    SELECT SINGLE * FROM zauth_admin_tab
    WHERE appname = 'DERMA'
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

    IF requested_authorizations-%action-dermatology = if_abap_behv=>mk-on.
      IF ls_auth-readflag = abap_true.
        result-%action-dermatology =  if_abap_behv=>auth-allowed.
      ELSE.
        result-%action-dermatology =  if_abap_behv=>auth-unauthorized .
      ENDIF.
    ENDIF."


  ENDMETHOD.

  METHOD earlynumbering_cba_med.
    SELECT opdbill, slno, zuuid FROM zderma_meddt
       FOR ALL ENTRIES IN @entities
       WHERE opdbill = @entities-opd_bill
       AND zuuid = @entities-zuuid
        INTO TABLE @DATA(lt_tab).
    DATA lv_itemno TYPE zopd_doc_ser-slno.
    DATA(lt_final_keys) = entities.
    DATA lv_ak TYPE zopd_doc_ser-slno.
    LOOP AT lt_final_keys INTO DATA(ls_final_key) .

      SELECT MAX( slno ) FROM zderma_med
       WHERE opd_bill = @ls_final_key-opd_bill
       AND zuuid = @ls_final_key-zuuid
       INTO @DATA(lv_itemno_db).

      SELECT MAX( slno ) FROM @lt_tab AS itemkeys
       WHERE opdbill = @ls_final_key-opd_bill
       AND zuuid = @ls_final_key-zuuid
       INTO @DATA(lv_itemno_dt).

      SORT : ls_final_key-%target BY slno ASCENDING.
      LOOP AT ls_final_key-%target INTO DATA(ls_item).

        IF ls_item-%is_draft = if_abap_behv=>mk-on.
          lv_itemno = lv_itemno_dt + 1.
        ELSE.
          lv_itemno = lv_itemno_db + 1.
          lv_itemno_db += 1.
        ENDIF.

        IF lt_tab IS NOT INITIAL.
          ls_item-slno = lv_itemno.
        ELSE.
          lv_ak = lv_ak + 1.
          ls_item-slno = lv_ak.
        ENDIF.


*        ls_item-slno = lv_itemno.
        ls_item-opdbill = ls_final_key-opd_bill.
        ls_item-zuuid = ls_final_key-zuuid.
        APPEND VALUE #( %cid = ls_item-%cid  %is_draft = ls_item-%is_draft %key = ls_item-%key  ) TO mapped-zopd_i_dermo_med.

      ENDLOOP.
      CLEAR : lv_itemno_db.
    ENDLOOP.
  ENDMETHOD.

  METHOD fetchpreviousdata.

    READ ENTITIES OF zopd_i_dermatology IN LOCAL MODE
      ENTITY zopd_i_dermatology
      ALL FIELDS WITH
      CORRESPONDING #( keys ) RESULT DATA(it_data).

    LOOP AT it_data INTO DATA(wa_data).

      IF it_data[ 1 ]-predata = 'Yes'.

        SELECT patient_id FROM zopd_bill
        FOR ALL ENTRIES IN @keys
          WHERE opd_bill = @keys-opd_bill
          INTO  @DATA(it_pat).
        ENDSELECT.

        SELECT * FROM zdermatology
        WHERE patientid  = @it_pat
        INTO TABLE @DATA(it_card).

        SORT it_card BY zcreatedat DESCENDING.

        READ TABLE it_card INDEX 1 INTO DATA(ls_card).

***-------------Child -----------------------------*

        READ ENTITIES OF zopd_i_dermatology IN LOCAL MODE
        ENTITY zopd_i_dermatology BY \_med
        ALL FIELDS
        WITH CORRESPONDING #( keys )
        RESULT DATA(lt_child).


        SELECT * FROM zderma_med
        WHERE opd_bill = @ls_card-opd_bill
        INTO TABLE @DATA(it_item).

        SORT it_item BY slno ASCENDING.


*---------------------------------------Parent --------------------------------------
        MODIFY ENTITIES OF zopd_i_dermatology IN LOCAL MODE
    ENTITY zopd_i_dermatology
    UPDATE FIELDS ( zchief_comp zhist_prst_ill zpain_scrn zpain_score  zpain_mngt zpain_loc zpain_dura zpain_char zpain_freq zpast_med_hist
      zfamily_hist zsocial_hist zcurr_medi zphy_sbp zphy_subp  zphy_prr zphy_res zphy_temp zphy_ht zphy_wt zphy_bmi zphy_wc zphy_rhy zgap_deve
      zgap_nutri zgap_others zrtvs zwdwn  zcons_abnrmfnd zdcoc zextre_abnrmfnd zappa zaao zneu_abnrmfnd ncal zeye_abnrmfnd ztnom zneck_abnrmfnd   zlym_neck        zlym_axillae     zlym_groin       zlym_abnrmfnd    zacol
      zgastro_abnrmfnd zpepi zpr zcard_abnrmfnd znoom znltgt zear_abnrmfnd zjmn zmuscu_abnrmfnd  znsbh znn  zipsst zhfan  znin zcbaan zabn zggban           zbin             zruein
      zluein  zrlein zllein zskin_abnrmfnd  zpro_dia  ztreat_inv_pln ztreat_mlt ztreat_hosp ztreat_extm_len  remarks ifother followdate
      derma_attachment derma_mimetype   derma_filename zcreatedby zcreatedat zchngdby zlcllastchanged zlastchanged  zallregy_pro    )

    WITH VALUE #( ( %key      = wa_data-%key
                    %is_draft = wa_data-%is_draft

zchief_comp      = ls_card-zchief_comp
zhist_prst_ill   = ls_card-zhist_prst_ill
zpain_scrn       = ls_card-zpain_scrn
zpain_score      = ls_card-zpain_score
zpain_mngt       = ls_card-zpain_mngt
zpain_loc        = ls_card-zpain_loc
zpain_dura       = ls_card-zpain_dura
zpain_char       = ls_card-zpain_char
zpain_freq       = ls_card-zpain_freq
zpast_med_hist   = ls_card-zpast_med_hist
zfamily_hist     = ls_card-zfamily_hist
zsocial_hist     = ls_card-zsocial_hist
zcurr_medi       = ls_card-zcurr_medi
zphy_sbp         = ls_card-zphy_sbp
zphy_subp        = ls_card-zphy_subp
zphy_prr         = ls_card-zphy_prr
zphy_res         = ls_card-zphy_res
zphy_temp        = ls_card-zphy_temp
zphy_ht          = ls_card-zphy_ht
zphy_wt          = ls_card-zphy_wt
zphy_bmi         = ls_card-zphy_wt
zphy_wc          = ls_card-zphy_wc
zphy_rhy         = ls_card-zphy_rhy
zgap_deve        = ls_card-zgap_deve
zgap_nutri       = ls_card-zgap_nutri
zgap_others      = ls_card-zgap_others
zrtvs            = ls_card-zrtvs
zwdwn            = ls_card-zwdwn
zcons_abnrmfnd   = ls_card-zcons_abnrmfnd
zdcoc            = ls_card-zdcoc
zextre_abnrmfnd  = ls_card-zextre_abnrmfnd
zappa            = ls_card-zappa
zaao             = ls_card-zaao
zneu_abnrmfnd    = ls_card-zneu_abnrmfnd
ncal             = ls_card-ncal
zeye_abnrmfnd    = ls_card-zeye_abnrmfnd
ztnom            = ls_card-ztnom
zneck_abnrmfnd   = ls_card-zneck_abnrmfnd
zlym_neck        = ls_card-zlym_neck
zlym_axillae     = ls_card-zlym_axillae
zlym_groin       = ls_card-zlym_groin
zlym_abnrmfnd    = ls_card-zlym_abnrmfnd
zacol            = ls_card-zacol
zgastro_abnrmfnd = ls_card-zgastro_abnrmfnd
zpepi            = ls_card-zpepi
zpr              = ls_card-zpr
zcard_abnrmfnd   = ls_card-zcard_abnrmfnd
znoom            = ls_card-znoom
znltgt           = ls_card-znltgt
zear_abnrmfnd    = ls_card-zear_abnrmfnd
zjmn             = ls_card-zjmn
zmuscu_abnrmfnd  = ls_card-zmuscu_abnrmfnd
znsbh            = ls_card-znsbh
znn              = ls_card-znn
zipsst           = ls_card-zipsst
zhfan            = ls_card-zhfan
znin             = ls_card-znin
zcbaan           = ls_card-zcbaan
zabn             = ls_card-zabn
zggban           = ls_card-zggban
zbin             = ls_card-zbin
zruein           = ls_card-zruein
zluein           = ls_card-zluein
zrlein           = ls_card-zrlein
zllein           = ls_card-zllein
zskin_abnrmfnd   = ls_card-zskin_abnrmfnd
zpro_dia         = ls_card-zpro_dia
ztreat_inv_pln   = ls_card-ztreat_inv_pln
ztreat_mlt       = ls_card-ztreat_mlt
ztreat_hosp      = ls_card-ztreat_hosp
ztreat_extm_len  = ls_card-ztreat_extm_len
remarks          = ls_card-remarks
ifother          = ls_card-ifother
followdate       = ls_card-followdate
zallregy_pro     = ls_card-zallregy_pro


%control  = VALUE #(

     zchief_comp       = if_abap_behv=>mk-on
     zhist_prst_ill    = if_abap_behv=>mk-on
     zpain_scrn        = if_abap_behv=>mk-on
     zpain_score       = if_abap_behv=>mk-on
     zpain_mngt        = if_abap_behv=>mk-on
     zpain_loc         = if_abap_behv=>mk-on
     zpain_dura        = if_abap_behv=>mk-on
     zpain_char        = if_abap_behv=>mk-on
     zpain_freq        = if_abap_behv=>mk-on
     zpast_med_hist    = if_abap_behv=>mk-on
     zfamily_hist      = if_abap_behv=>mk-on
     zsocial_hist      = if_abap_behv=>mk-on
     zcurr_medi        = if_abap_behv=>mk-on
     zphy_sbp          = if_abap_behv=>mk-on
     zphy_subp         = if_abap_behv=>mk-on
     zphy_prr          = if_abap_behv=>mk-on
     zphy_res          = if_abap_behv=>mk-on
     zphy_temp         = if_abap_behv=>mk-on
     zphy_ht           = if_abap_behv=>mk-on
     zphy_wt           = if_abap_behv=>mk-on
     zphy_bmi          = if_abap_behv=>mk-on
     zphy_wc           = if_abap_behv=>mk-on
     zphy_rhy          = if_abap_behv=>mk-on
     zgap_deve         = if_abap_behv=>mk-on
     zgap_nutri        = if_abap_behv=>mk-on
     zgap_others       = if_abap_behv=>mk-on
     zrtvs             = if_abap_behv=>mk-on
     zwdwn             = if_abap_behv=>mk-on
     zcons_abnrmfnd    = if_abap_behv=>mk-on
     zdcoc             = if_abap_behv=>mk-on
     zextre_abnrmfnd   = if_abap_behv=>mk-on
     zappa             = if_abap_behv=>mk-on
     zaao              = if_abap_behv=>mk-on
     zneu_abnrmfnd     = if_abap_behv=>mk-on
     ncal              = if_abap_behv=>mk-on
     zeye_abnrmfnd     = if_abap_behv=>mk-on
     ztnom             = if_abap_behv=>mk-on
     zneck_abnrmfnd    = if_abap_behv=>mk-on
     zlym_neck         = if_abap_behv=>mk-on
     zlym_axillae      = if_abap_behv=>mk-on
     zlym_groin        = if_abap_behv=>mk-on
     zlym_abnrmfnd     = if_abap_behv=>mk-on
     zacol             = if_abap_behv=>mk-on
     zgastro_abnrmfnd  = if_abap_behv=>mk-on
     zpepi             = if_abap_behv=>mk-on
     zpr               = if_abap_behv=>mk-on
     zcard_abnrmfnd    = if_abap_behv=>mk-on
     znoom             = if_abap_behv=>mk-on
     znltgt            = if_abap_behv=>mk-on
     zear_abnrmfnd     = if_abap_behv=>mk-on
     zjmn              = if_abap_behv=>mk-on
     zmuscu_abnrmfnd   = if_abap_behv=>mk-on
     znsbh             = if_abap_behv=>mk-on
     znn               = if_abap_behv=>mk-on
     zipsst            = if_abap_behv=>mk-on
     zhfan             = if_abap_behv=>mk-on
     znin              = if_abap_behv=>mk-on
     zcbaan            = if_abap_behv=>mk-on
     zabn              = if_abap_behv=>mk-on
     zggban            = if_abap_behv=>mk-on
     zbin              = if_abap_behv=>mk-on
     zruein            = if_abap_behv=>mk-on
     zluein            = if_abap_behv=>mk-on
     zrlein            = if_abap_behv=>mk-on
     zllein            = if_abap_behv=>mk-on
     zskin_abnrmfnd    = if_abap_behv=>mk-on
     zpro_dia          = if_abap_behv=>mk-on
     ztreat_inv_pln    = if_abap_behv=>mk-on
     ztreat_mlt        = if_abap_behv=>mk-on
     ztreat_hosp       = if_abap_behv=>mk-on
     ztreat_extm_len   = if_abap_behv=>mk-on
     remarks           = if_abap_behv=>mk-on
     ifother           = if_abap_behv=>mk-on
     followdate        = if_abap_behv=>mk-on
     zallregy_pro      = if_abap_behv=>mk-on
      ) ) ).


**-----------------------------WORKING CODE -------------------------------------------*

        LOOP AT it_item INTO DATA(ls_item).
          READ TABLE lt_child INTO DATA(ls_child) WITH KEY opdbill = ls_item-opd_bill.

          ls_child-%is_draft  = '01'.
          ls_child-zuuid      = wa_data-zuuid.
          ls_child-opdbill   = wa_data-opd_bill.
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

        MODIFY ENTITIES OF zopd_i_dermatology IN LOCAL MODE
          ENTITY zopd_i_dermatology
            CREATE BY \_med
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
ENDCLASS.
