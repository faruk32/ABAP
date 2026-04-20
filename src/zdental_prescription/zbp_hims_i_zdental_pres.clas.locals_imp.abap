CLASS lhc_zhims_i_zdental_pres DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.

    METHODS get_instance_authorizations FOR INSTANCE AUTHORIZATION
      IMPORTING keys REQUEST requested_authorizations FOR zhims_i_zdental_pres RESULT result.

    METHODS get_global_authorizations FOR GLOBAL AUTHORIZATION
      IMPORTING REQUEST requested_authorizations FOR zhims_i_zdental_pres RESULT result.

    METHODS print FOR MODIFY
      IMPORTING keys FOR ACTION zhims_i_zdental_pres~print.
    METHODS fetchopd_data FOR DETERMINE ON MODIFY
      IMPORTING keys FOR zhims_i_zdental_pres~fetchopd_data.
    METHODS sys_datetime FOR DETERMINE ON SAVE
      IMPORTING keys FOR zhims_i_zdental_pres~sys_datetime.
    METHODS get_instance_features FOR INSTANCE FEATURES
      IMPORTING keys REQUEST requested_features FOR zhims_i_zdental_pres RESULT result.
    METHODS fetchpreviousdata FOR DETERMINE ON MODIFY
      IMPORTING keys FOR zhims_i_zdental_pres~fetchpreviousdata.

    METHODS  __json2abap
      IMPORTING
        ir_input_data TYPE data
      CHANGING
        cr_abap_data  TYPE data.

    METHODS earlynumbering_cba_med FOR NUMBERING
      IMPORTING entities FOR CREATE zhims_i_zdental_pres\_med.

ENDCLASS.

CLASS lhc_zhims_i_zdental_pres IMPLEMENTATION.

  METHOD get_instance_authorizations.
  ENDMETHOD.

  METHOD get_global_authorizations.

    TRY.
        DATA(lv_user_bp) = cl_abap_context_info=>get_user_business_partner_id( ).
      CATCH cx_abap_context_info_error.
        ""handle exception
    ENDTRY.
    SELECT SINGLE * FROM zauth_admin_tab
    WHERE appname = 'DENTAL'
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

    IF requested_authorizations-%action-print = if_abap_behv=>mk-on.
      IF ls_auth-readflag = abap_true.
        result-%action-print =  if_abap_behv=>auth-allowed.
      ELSE.
        result-%action-print =  if_abap_behv=>auth-unauthorized .
      ENDIF.
    ENDIF."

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


  METHOD print.

    TYPES: BEGIN OF ty_row1_val,
             prie1 TYPE zprimaryt,
             prid1 TYPE zprimaryt,
             pric1 TYPE zprimaryt,
             prib1 TYPE zprimaryt,
             pria1 TYPE zprimaryt,
             pria2 TYPE zprimaryt,
             prib2 TYPE zprimaryt,
             pric2 TYPE zprimaryt,
             prid2 TYPE zprimaryt,
             prie2 TYPE zprimaryt,
           END OF ty_row1_val.

    TYPES: BEGIN OF ty_row2_val,
             pre8a TYPE zpermanentt,
             pre7a TYPE zpermanentt,
             pre6a TYPE zpermanentt,
             pre5a TYPE zpermanentt,
             pre4a TYPE zpermanentt,
             pre3a TYPE zpermanentt,
             pre2a TYPE zpermanentt,
             pre1a TYPE zpermanentt,
             pre1b TYPE zpermanentt,
             pre2b TYPE zpermanentt,
             pre3b TYPE zpermanentt,
             pre4b TYPE zpermanentt,
             pre5b TYPE zpermanentt,
             pre6b TYPE zpermanentt,
             pre7b TYPE zpermanentt,
             pre8b TYPE zpermanentt,
           END OF ty_row2_val.

    TYPES: BEGIN OF ty_row3_val1,
             in16 TYPE zperiodontali,
             in11 TYPE zperiodontali,
             in26 TYPE zperiodontali,
           END OF ty_row3_val1.

    TYPES: BEGIN OF ty_row3_val2,
             in46 TYPE zperiodontali,
             in31 TYPE zperiodontali,
             in36 TYPE zperiodontali,
           END OF ty_row3_val2.

    TYPES: BEGIN OF ty_medicine,
             medi     TYPE zmoleculedes,
             route    TYPE zroute,
             dosage   TYPE zdose,
             value    TYPE n LENGTH 3,
             duration TYPE zmeddurn,
             when     TYPE zwhen,
           END OF ty_medicine.

    TYPES: BEGIN OF ty_med_others,
             medi_other TYPE zmoleculedes,
             others     TYPE c LENGTH 40,
           END OF ty_med_others.

    DATA: it_row1_val  TYPE STANDARD TABLE OF ty_row1_val,
          wa_row1_val  TYPE ty_row1_val,
          it_row2_val  TYPE STANDARD TABLE OF ty_row2_val,
          wa_row2_val  TYPE ty_row2_val,
          it_row3_val1 TYPE STANDARD TABLE OF ty_row3_val1,
          wa_row3_val1 TYPE ty_row3_val1,
          it_row3_val2 TYPE STANDARD TABLE OF ty_row3_val2,
          wa_row3_val2 TYPE ty_row3_val2,
          it_medicine  TYPE STANDARD TABLE OF ty_medicine,
          wa_medicine  TYPE ty_medicine,
          it_medoth    TYPE STANDARD TABLE OF ty_med_others,
          wa_medoth    TYPE ty_med_others.

    TYPES: BEGIN OF ty_form1,
             opd_bill       TYPE zadm_id,
             patname        TYPE string,
             doc_name       TYPE zdoctorname,
             bill_date      TYPE zdate,
             pat_age        TYPE c LENGTH 50,
             uhid           TYPE zadm_id,
             gender         TYPE zgender,
             vist_date      TYPE zdate,
             payername      TYPE c LENGTH 120,
             chieftxt       TYPE zchif_comp1000,
             chiefvalue     TYPE zchif_comp1000,
             present_txt    TYPE zchif_comp1000,
             present_val    TYPE zchif_comp1000,
             allergy_txt    TYPE zchif_comp1000,
             allergy_val    TYPE zchif_comp1000,
             nopain         TYPE  c LENGTH 1,
             pain           TYPE c LENGTH 1,
             pain_score     TYPE zpainscore,
             pmd_no         TYPE c LENGTH 1,
             pmd_yes        TYPE c LENGTH 1,
             past_medi      TYPE string,
             family_hist    TYPE string,
             social_hist    TYPE string,
             current_medi   TYPE string,
             oral           TYPE string,
             others         TYPE string,
             pdfd           TYPE zchif_comp1000,
             inv_plan       TYPE zchif_comp1000,
             medi_adv       TYPE zchif_comp1000,
             hr_yes         TYPE c LENGTH 1,
             hr_no          TYPE c LENGTH 1,
             elos           TYPE zchif_comp1000,
             remarks_val    TYPE zchif_comp1000,
             follow_dt      TYPE zdate,
             doc_name2      TYPE zchiefcomp,
             doc_deg        TYPE zchiefcomp,
             signature      TYPE zattach,
             doc_reg_no     TYPE c LENGTH 60,
             curr_date      TYPE datum,
             curr_time      TYPE uzeit,
             row1_val       TYPE STANDARD TABLE OF ty_row1_val WITH NON-UNIQUE DEFAULT KEY,
             row2_val       TYPE STANDARD TABLE OF ty_row2_val WITH NON-UNIQUE DEFAULT KEY,
             row3_val1      TYPE STANDARD TABLE OF ty_row3_val1 WITH NON-UNIQUE DEFAULT KEY,
             row3_val2      TYPE STANDARD TABLE OF ty_row3_val2 WITH NON-UNIQUE DEFAULT KEY,
             discharge_item TYPE STANDARD TABLE OF ty_medicine WITH NON-UNIQUE DEFAULT KEY,
             row_other      TYPE STANDARD TABLE OF ty_med_others WITH NON-UNIQUE DEFAULT KEY,
           END OF ty_form1.
    DATA : it_xml TYPE STANDARD TABLE OF ty_form1,
           wa_xml TYPE ty_form1.
****************************************************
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

    DATA: rs_form TYPE ty_form_body.
    DATA: rs_template TYPE ty_template_body.

    DATA: ls_cookies TYPE if_web_http_request=>cookies .
    DATA: base64encoder TYPE REF TO cl_web_http_utility.
    DATA(demo_mode) = abap_false.

    DATA http_header_fields  TYPE if_web_http_request=>name_value_pairs  .
    DATA tpuser TYPE string.
    DATA tppassword TYPE string.
    DATA temp_keys LIKE keys.
    DATA: lv_cdate TYPE datum .

    DATA: e_months TYPE i,
          e_days   TYPE i,
          e_years  TYPE i,
          e_year   TYPE string,
          e_month  TYPE string,
          e_day    TYPE string.

    TRY.
        DATA(time_zone) = cl_abap_context_info=>get_user_time_zone( ).
      CATCH cx_abap_context_info_error.
        "handle exception
    ENDTRY.
    GET TIME STAMP FIELD DATA(systime).
    CONVERT TIME STAMP systime TIME ZONE time_zone INTO TIME DATA(systime_local).
    CONVERT TIME STAMP systime TIME ZONE time_zone INTO DATE DATA(sys_date).
**********************************************************************
    READ ENTITIES OF zhims_i_zdental_pres IN LOCAL MODE
    ENTITY zhims_i_zdental_pres  ALL FIELDS WITH
    CORRESPONDING #( keys )
    RESULT DATA(it_dental).

    READ ENTITIES OF zhims_i_zdental_pres IN LOCAL MODE
    ENTITY zhims_i_zdental_pres BY \_med ALL FIELDS WITH
    CORRESPONDING #( keys )
    RESULT DATA(it_dental_med).

    LOOP AT it_dental ASSIGNING FIELD-SYMBOL(<fs_opd_dental_pdf>).

      SELECT SINGLE * FROM zhims_i_zopd_nursing_station
            WHERE opdbill = @<fs_opd_dental_pdf>-opd_bill
            INTO @DATA(ls_nurs_detl).

      SELECT SINGLE * FROM zopd_bill
      WHERE opd_bill = @<fs_opd_dental_pdf>-opd_bill
      INTO @DATA(ls_payer).

      SELECT SINGLE * FROM zclinic_book
      WHERE opd_id = @<fs_opd_dental_pdf>-opd_bill
      AND doctorid = @<fs_opd_dental_pdf>-doctorid
      INTO @DATA(ls_clinic).

      SELECT SINGLE * FROM zpatient_reg
      WHERE customerid EQ @<fs_opd_dental_pdf>-patientid
      INTO  @DATA(ls_patreg).


      DATA(obj_class) = NEW zdate_to_age(  ).

      lv_cdate = sys_date.
      obj_class->date_to_age( EXPORTING i_from_date = ls_patreg-zdob i_to_date = lv_cdate IMPORTING e_age_years = e_years e_age_months = e_months e_age_days = e_days ).
      e_year = e_years.
      e_month = e_months.
      e_day = e_days.

      SHIFT ls_patreg-zage LEFT DELETING LEADING '0'.
      IF ls_patreg-zdob IS NOT INITIAL.
        IF e_year IS NOT INITIAL AND e_month IS NOT INITIAL AND e_day IS NOT INITIAL.
          CONCATENATE e_year 'Year(s)' e_month 'Month(s)' e_day 'Day(s)' INTO wa_xml-pat_age SEPARATED BY space.
        ELSEIF e_year IS INITIAL AND e_month IS NOT INITIAL AND e_day IS NOT INITIAL.
          CONCATENATE  e_month 'Month(s)' e_day 'Day(s)' INTO wa_xml-pat_age SEPARATED BY space.
        ELSEIF e_year IS INITIAL AND e_month IS INITIAL AND e_day IS NOT INITIAL .
          CONCATENATE e_day 'Day(s)' INTO wa_xml-pat_age SEPARATED BY space.
        ENDIF.
      ELSE.
        CONCATENATE ls_patreg-zage ls_patreg-zage_unit INTO wa_xml-pat_age SEPARATED BY space.
      ENDIF.
      CONCATENATE ls_patreg-ztitle ls_patreg-zfname ls_patreg-zmname ls_patreg-zlname INTO wa_xml-patname SEPARATED BY space.
      wa_xml-payername         = ls_payer-payername.
      wa_xml-opd_bill          = <fs_opd_dental_pdf>-opd_bill.
*      wa_xml-patname           = ls_payer-pat_name.
      wa_xml-doc_name          = ls_clinic-docname.
      wa_xml-bill_date         = ls_payer-zdate.
      wa_xml-uhid              = <fs_opd_dental_pdf>-patientid.
      wa_xml-gender            = ls_patreg-zgender.
      wa_xml-vist_date         = ls_clinic-book_date.


      IF <fs_opd_dental_pdf>-chiefcomp IS NOT INITIAL.
        wa_xml-chieftxt = 'Chief Complaint:'.
        wa_xml-chiefvalue  = <fs_opd_dental_pdf>-chiefcomp.
      ENDIF.
      IF <fs_opd_dental_pdf>-histprestillness IS NOT INITIAL.
        wa_xml-present_txt = 'History of Present Illness:'.
        wa_xml-present_val  = <fs_opd_dental_pdf>-histprestillness.
      ENDIF.
      IF <fs_opd_dental_pdf>-allergy IS NOT INITIAL.
        wa_xml-allergy_txt = 'Allergy Profile:'.
        wa_xml-allergy_val  = <fs_opd_dental_pdf>-allergy.
      ENDIF.

      IF <fs_opd_dental_pdf>-painscreening = 'YES'.
        wa_xml-nopain        = '0'.
        wa_xml-pain          = '1'.
        wa_xml-pain_score    = <fs_opd_dental_pdf>-painscore.
      ELSEIF <fs_opd_dental_pdf>-painscreening = 'NO'.
        wa_xml-nopain        = '1'.
        wa_xml-pain          = '0'.
      ENDIF.

****   Added By Avik Sur 31.03.2026
      IF <fs_opd_dental_pdf>-painmanage = 'YES'.
        wa_xml-pmd_no      = '0'.
        wa_xml-pmd_yes      = '1'.
      ELSEIF  <fs_opd_dental_pdf>-painmanage = 'NO'.
        wa_xml-pmd_no      = '1'.
        wa_xml-pmd_yes      = '0'.
      ENDIF.
****   Added By Avik Sur 31.03.2026

      wa_xml-past_medi     = <fs_opd_dental_pdf>-medhist.
      wa_xml-family_hist   = <fs_opd_dental_pdf>-famhist.
      wa_xml-social_hist   = <fs_opd_dental_pdf>-sochist.

      wa_xml-current_medi  = <fs_opd_dental_pdf>-currmed.
*      SELECT SINGLE attachment FROM zdoctor_sign WHERE doctoruserid = @<fs_opd_dental_pdf>-zcreatedby INTO @wa_xml-signature.

      DATA docid TYPE zdoc_visit_id.
      SELECT SINGLE * FROM zdoctor_sign WHERE doctoruserid = @<fs_opd_dental_pdf>-zcreatedby INTO @DATA(doc_detils).
      docid = doc_detils-doctorid.
      DATA(lv_doc_id) = |{ docid ALPHA = IN }|.
      SELECT SINGLE * FROM zvh_doctors WHERE doctorid = @lv_doc_id
      INTO @DATA(ls_doctor).
      wa_xml-doc_deg    = ls_doctor-doctordegree.
      wa_xml-doc_reg_no = ls_doctor-doctorreg.
      wa_xml-doc_name2  = ls_doctor-doctorname.

      wa_xml-signature  = doc_detils-attachment.

      wa_row1_val-prie1               = <fs_opd_dental_pdf>-el.
      wa_row1_val-prid1               =  <fs_opd_dental_pdf>-dl.
      wa_row1_val-pric1               = <fs_opd_dental_pdf>-cl.
      wa_row1_val-prib1               = <fs_opd_dental_pdf>-bl.
      wa_row1_val-pria1               = <fs_opd_dental_pdf>-al .
      wa_row1_val-prie2               = <fs_opd_dental_pdf>-er.
      wa_row1_val-prid2               = <fs_opd_dental_pdf>-dr.
      wa_row1_val-pric2               = <fs_opd_dental_pdf>-cr.
      wa_row1_val-prib2               = <fs_opd_dental_pdf>-br.
      wa_row1_val-pria2               = <fs_opd_dental_pdf>-ar.


      wa_row2_val-pre1a                = <fs_opd_dental_pdf>-l1.
      wa_row2_val-pre2a                = <fs_opd_dental_pdf>-l2.
      wa_row2_val-pre3a                = <fs_opd_dental_pdf>-l3.
      wa_row2_val-pre4a                = <fs_opd_dental_pdf>-l4.
      wa_row2_val-pre5a                = <fs_opd_dental_pdf>-l5.
      wa_row2_val-pre6a                = <fs_opd_dental_pdf>-l6.
      wa_row2_val-pre7a                = <fs_opd_dental_pdf>-l7.
      wa_row2_val-pre8a                = <fs_opd_dental_pdf>-l8.
      wa_row2_val-pre1b                = <fs_opd_dental_pdf>-r1.
      wa_row2_val-pre2b                = <fs_opd_dental_pdf>-r2.
      wa_row2_val-pre3b                = <fs_opd_dental_pdf>-r3.
      wa_row2_val-pre4b                = <fs_opd_dental_pdf>-r4.
      wa_row2_val-pre5b                = <fs_opd_dental_pdf>-r5.
      wa_row2_val-pre6b                = <fs_opd_dental_pdf>-r6.
      wa_row2_val-pre7b                = <fs_opd_dental_pdf>-r7.
      wa_row2_val-pre8b                = <fs_opd_dental_pdf>-r8.

      wa_row3_val1-in11                = <fs_opd_dental_pdf>-c11.
      wa_row3_val1-in16                = <fs_opd_dental_pdf>-c16.
      wa_row3_val1-in26                = <fs_opd_dental_pdf>-c26.

      wa_row3_val2-in31                = <fs_opd_dental_pdf>-c31.
      wa_row3_val2-in46                = <fs_opd_dental_pdf>-c46.
      wa_row3_val2-in36                = <fs_opd_dental_pdf>-c36.

      SORT : it_dental_med BY slno ASCENDING.
*      DATA(note_flag) = 1.
      LOOP AT it_dental_med ASSIGNING FIELD-SYMBOL(<fs_med_pdf>).
        wa_medicine-medi  =       <fs_med_pdf>-medcinname.
        wa_medicine-route  =       <fs_med_pdf>-route .
        wa_medicine-dosage =      <fs_med_pdf>-dosage.
        wa_medicine-value  =       <fs_med_pdf>-value .
        wa_medicine-duration   =       <fs_med_pdf>-duration .
        wa_medicine-when   =       <fs_med_pdf>-zwhen .
        IF <fs_med_pdf>-note IS NOT INITIAL.
          wa_medoth-medi_other = <fs_med_pdf>-medcinname.
          wa_medoth-others = <fs_med_pdf>-note.

          APPEND wa_medoth TO it_medoth.
          CLEAR: wa_medoth.
        ENDIF.

        APPEND wa_medicine TO it_medicine.
        CLEAR: wa_medicine.
      ENDLOOP.

      APPEND wa_row1_val TO it_row1_val.
      CLEAR: wa_row1_val.
      APPEND wa_row2_val TO it_row2_val.
      CLEAR: wa_row2_val.
      APPEND wa_row3_val1 TO it_row3_val1.
      CLEAR: wa_row3_val1.
      APPEND wa_row3_val2 TO it_row3_val2.
      CLEAR: wa_row3_val2.

      wa_xml-oral          = <fs_opd_dental_pdf>-oralhygsts.
      wa_xml-others        = <fs_opd_dental_pdf>-others.
      wa_xml-pdfd          = <fs_opd_dental_pdf>-fdiagnosis.
      wa_xml-inv_plan      = <fs_opd_dental_pdf>-investigation.
      wa_xml-medi_adv      = <fs_opd_dental_pdf>-treatment.
      IF <fs_opd_dental_pdf>-hospitalization = 'YES'.
        wa_xml-hr_yes = '1'.
        wa_xml-hr_no = '0'.
        wa_xml-elos = <fs_opd_dental_pdf>-stay.
      ELSEIF <fs_opd_dental_pdf>-hospitalization = 'NO'.
        wa_xml-hr_yes = '0'.
        wa_xml-hr_no = '1'.
      ENDIF.

      wa_xml-remarks_val = <fs_opd_dental_pdf>-remarks.
      wa_xml-follow_dt = <fs_opd_dental_pdf>-fdate.
      wa_xml-curr_date = sys_date.
      wa_xml-curr_time = systime_local.

      MOVE-CORRESPONDING it_row1_val TO wa_xml-row1_val.
      MOVE-CORRESPONDING it_row2_val TO wa_xml-row2_val.
      MOVE-CORRESPONDING it_row3_val1 TO wa_xml-row3_val1.
      MOVE-CORRESPONDING it_row3_val2 TO wa_xml-row3_val2.
      MOVE-CORRESPONDING it_medicine TO wa_xml-discharge_item.
      MOVE-CORRESPONDING it_medoth TO wa_xml-row_other.

*** Start of Change SAPEX
*      wa_xml-allergy = <fs_opd_dental_pdf>-allergy.
*      wa_xml-remarks = <fs_opd_dental_pdf>-remarks.
*      wa_xml-follow_date = <fs_opd_dental_pdf>-fdate.
*      wa_xml-investigation = <fs_opd_dental_pdf>-investigation.
*
*      SELECT SINGLE * FROM zvh_doctors WHERE doctorid = @<fs_opd_dental_pdf>-doctorid
*      INTO @DATA(doc_details).
*
*      wa_xml-doc_degree  = doc_details-doctordegree.
*      wa_xml-doc_reg  = doc_details-doctorreg.
*      wa_xml-docname2 = ls_clinic-docname.
*
*      READ ENTITIES OF zhims_i_zdental_pres IN LOCAL MODE
*      ENTITY zhims_i_zdental_pres  BY \_med ALL FIELDS WITH
*       CORRESPONDING #( keys )
*       RESULT DATA(it_med).
*      IF it_med IS NOT INITIAL.
*        DATA(note_flag) = 1.
*        wa_xml-med_item = VALUE #( FOR lwa_med IN it_med
*                    ( med_name  = lwa_med-medcinname
*                       med_route = lwa_med-route
*                      med_fre   = lwa_med-dosage
*                       med_valu  = lwa_med-value
*                        med_dur   = lwa_med-duration
*                        med_when  = lwa_med-zwhen ) ).
*
*        LOOP AT it_med INTO DATA(lwa_med1).
*          IF lwa_med1-note IS NOT INITIAL.
*            IF note_flag = 1.
*              wa_note-notetxt = 'NOTE :'.
*              note_flag += 1.
*            ENDIF.
*          ENDIF.
*          CONCATENATE lwa_med1-medcinname ':' lwa_med1-note INTO wa_note-notevalue SEPARATED BY space.
*          APPEND wa_note TO it_note.
*          CLEAR:  wa_note.
*        ENDLOOP.
*
*        wa_xml-note = it_note.
*      ENDIF.
*** End of Change SAPEX

      DATA(lo_xml_conv2) = cl_sxml_string_writer=>create( type = if_sxml=>co_xt_xml10 ).
      CALL TRANSFORMATION zopd_dental_trans SOURCE root = wa_xml  RESULT XML lo_xml_conv2.

      DATA(ls_output_pres) = lo_xml_conv2->get_output(  ).


      TRY.
          "create http destination by url; API endpoint for API sandbox
          DATA(lo_http_destination_pres) =
            cl_http_destination_provider=>create_by_url( 'https://sap-cloud-sp42aw1w.authentication.us10.hana.ondemand.com/oauth/token?grant_type=client_credentials' ).

          DATA(lo_web_http_client_pres) = cl_web_http_client_manager=>create_by_http_destination( lo_http_destination_pres ) .

          "adding headers
          DATA(lo_web_http_request_pres) = lo_web_http_client_pres->get_http_request( ).
          lo_web_http_request_pres->set_header_fields( VALUE #(
          (  name = 'Authorization' value = 'basic' )
*        (  NAME = 'DataServiceVersion' VALUE = '2.0' )
          (  name = 'Accept' value = 'application/json' )
          (  name = 'token_type' value = 'bearer' )
           ) ).


          " GET CSRF token
*        LO_WEB_HTTP_CLIENT->GET_HTTP_REQUEST( )->SET_URI_PATH( I_URI_PATH = RELATIVE_URL ).
          lo_web_http_client_pres->get_http_request( )->set_authorization_basic( i_username = 'sb-b924b7f4-d854-4c1d-b702-76fa16f90314!b303703|ads-xsappname!b65488'
          i_password = '067e266a-f22d-406e-966d-d68bff442dc7$e52Zq91IbnUxtS9FfyHGWrGp1Ma1gpL9fjvR5Co_7o8=' ).
          lo_web_http_client_pres->get_http_request( )->set_header_fields( http_header_fields ).


          DATA(http_response_pres) = lo_web_http_client_pres->execute( if_web_http_client=>post ).  "--> works
          DATA(http_status_code_pres) = http_response_pres->get_status( ).
          DATA(x_csrf_token_pres) =  http_response_pres->get_header_field( 'x-csrf-token' ).


          DATA(cookies_pres) = http_response_pres->get_cookies(  ).
          DATA(http_response_body_pres) =  http_response_pres->get_text( ).

          http_header_fields = VALUE #( ( name = if_web_http_header=>accept value = |application/json| )
                                ( name = 'x-csrf-token' value =  x_csrf_token_pres )
                                ).
          LOOP AT cookies_pres ASSIGNING FIELD-SYMBOL(<fs_cookies_pres>).
            lo_web_http_client_pres->get_http_request(  )->set_cookie( i_name = <fs_cookies_pres>-name i_path = <fs_cookies_pres>-path i_value = <fs_cookies_pres>-value
                                                           i_domain = <fs_cookies_pres>-domain i_expires = <fs_cookies_pres>-expires i_secure = <fs_cookies_pres>-secure ).
          ENDLOOP.
          lo_web_http_client_pres->get_http_request( )->set_header_fields( http_header_fields ).

          "set request method and execute request
          DATA(lo_web_http_response_pres) = lo_web_http_client_pres->execute( if_web_http_client=>get ).
          DATA(bearer_pres) = lo_web_http_response_pres->get_header_field( 'access_token' ).
          DATA(lv_response_pres) = lo_web_http_response_pres->get_text( ).
          DATA(lv_header_ipd) = lo_web_http_response_pres->get_header_field( i_name = 'access_token' ).

        CATCH cx_http_dest_provider_error cx_web_http_client_error cx_web_message_error.
          "error handling
      ENDTRY.


      SPLIT lv_response_pres AT ',' INTO TABLE DATA(itab_pres).

      LOOP AT itab_pres INTO DATA(ls_tab_pres).

        IF sy-tabix EQ 1.
          SHIFT ls_tab_pres BY 17 PLACES LEFT.     "Deleting {"access_token":"
*        SHIFT LS_TAB by 1 places RIGHT.
          DATA(w_len_pres) = strlen( ls_tab_pres ).
          w_len_pres = w_len_pres - 1.
*        subtract 1 from W_LEN.
          DATA(lv_token_pres) = ls_tab_pres+0(w_len_pres).
*        DATA(Bearer_token) = 'Bearer' <token>
          CONCATENATE 'Bearer' lv_token_pres INTO DATA(bearer_token_pres) SEPARATED BY space.

        ENDIF.

      ENDLOOP.

**********************************************************************
*                           Call Adobe Form
**********************************************************************

* Start Changes by Ishani Jana

      " Prepare form name based on location
      DATA(lv_form_name) = COND string( WHEN ls_patreg-zloc_detl = 'KOLKATA'
                                         THEN 'ZOPD_PRES_DENTAL_V2'
                                        WHEN ls_patreg-zloc_detl = 'SILIGURI'
                                         THEN 'ZSL_DENTAL' ).

      " Dynamically construct the endpoint string (Note the shorter URL path here)
      DATA(lv_endpoint1) = |https://adsrestapi-formsprocessing.cfapps.us10.hana.ondemand.com/v1/forms/{ lv_form_name }|.

* End Changes by Ishani Jana

      TRY.
          "create http destination by url; API endpoint for API sandbox
          DATA(lo_http_destination2_pres) =
          cl_http_destination_provider=>create_by_url( lv_endpoint1 ).           " Added by Ishani Jana
*          cl_http_destination_provider=>create_by_url( 'https://adsrestapi-formsprocessing.cfapps.us10.hana.ondemand.com/v1/forms/ZOPD_PRES_DENTAL_V2' ).

          CLEAR lv_endpoint1.

          "create HTTP client by destination
          DATA(lo_web_http_client2_pres) = cl_web_http_client_manager=>create_by_http_destination( lo_http_destination2_pres ) .

          "adding headers
          DATA(lo_web_http_request2_pres) = lo_web_http_client2_pres->get_http_request( ).
          lo_web_http_request2_pres->set_header_fields( VALUE #(
          (  name = if_web_http_header=>authorization value = bearer_token_pres )
          (  name = 'TPUSER' value = 'sb-b924b7f4-d854-4c1d-b702-76fa16f90314!b303703|ads-xsappname!b65488' )
          (  name = 'TPPASSWORD' value = '067e266a-f22d-406e-966d-d68bff442dc7$e52Zq91IbnUxtS9FfyHGWrGp1Ma1gpL9fjvR5Co_7o8=' )
          (  name = 'DataServiceVersion' value = '2.0' )
          (  name = if_web_http_header=>accept value = 'application/json' )
           ) ).

          "set request method and execute request
          DATA(lo_web_http_response2_pres) = lo_web_http_client2_pres->execute( if_web_http_client=>get ).
          DATA(lv_response2_pres) = lo_web_http_response2_pres->get_text( ).


          DATA lr_data_pres TYPE REF TO data.
          lr_data_pres = /ui2/cl_json=>generate(
            json        = lv_response2_pres
            pretty_name = /ui2/cl_json=>pretty_mode-camel_case
          ).
          IF lr_data_pres IS BOUND.
            ASSIGN lr_data_pres->* TO FIELD-SYMBOL(<data3>).
            __json2abap(
              EXPORTING
                ir_input_data = <data3>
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
          DATA(lo_http_destination3_pres) =
          cl_http_destination_provider=>create_by_url( lv_endpoint2 ).                        " Added by Ishani Jana
*          cl_http_destination_provider=>create_by_url( 'https://adsrestapi-formsprocessing.cfapps.us10.hana.ondemand.com/v1/forms/ZOPD_PRES_DENTAL_V2/templates/ZOPD_PRES_DENTAL_V2' ).

          "create HTTP client by destination
          DATA(lo_web_http_client3_pres) = cl_web_http_client_manager=>create_by_http_destination( lo_http_destination3_pres ) .

          "adding headers
          DATA(lo_web_http_request3_pres) = lo_web_http_client3_pres->get_http_request( ).
          lo_web_http_request3_pres->set_header_fields( VALUE #(
          (  name = 'Authorization' value = bearer_token_pres )
          (  name = 'TPUSER' value = 'sb-b924b7f4-d854-4c1d-b702-76fa16f90314!b303703|ads-xsappname!b65488' )
          (  name = 'TPPASSWORD' value = '067e266a-f22d-406e-966d-d68bff442dc7$e52Zq91IbnUxtS9FfyHGWrGp1Ma1gpL9fjvR5Co_7o8=' )
          (  name = 'DataServiceVersion' value = '2.0' )
          (  name = 'Accept' value = 'application/json' )
          (  name = 'Content-Type' value = 'application/json' )
           ) ).

          TRY.
              lo_web_http_request3_pres->set_text( '{"changeNotAllowed":false,"embedFont":0,"formLocale":"en_US","printQueue":"PRINT_QUEUE","formType":"print","printNotAllowed":false,"taggedPdf":1,"xdpTemplate":"YY1_ZPHARMACY_SALE/YY1_ZPHARMACY_SALE"}' ).
            CATCH  cx_web_message_error   INTO DATA(lx_msg_error_pres).

          ENDTRY.
          "set request method and execute request
          TRY.
              DATA(lo_web_http_response3_pres) = lo_web_http_client3_pres->execute( if_web_http_client=>get ).
            CATCH cx_web_http_client_error  INTO DATA(lx_httpclnt_pres).

          ENDTRY.
          DATA(lv_response3_pres) = lo_web_http_response3_pres->get_text( ).
*        data(lv_xml) = cl_web_http_utility=>encode_base64( LO_WEB_HTTP_RESPONSE3 )

        CATCH cx_http_dest_provider_error cx_web_http_client_error cx_web_message_error.
          "error handling
      ENDTRY.

      DATA lr_data4 TYPE REF TO data.
      lr_data4 = /ui2/cl_json=>generate(
        json        = lv_response3_pres
        pretty_name = /ui2/cl_json=>pretty_mode-camel_case
      ).
      IF lr_data4 IS BOUND.
        ASSIGN lr_data4->* TO FIELD-SYMBOL(<data4>).
        __json2abap(
          EXPORTING
            ir_input_data = <data4>
          CHANGING
            cr_abap_data  = rs_template
        ).
      ENDIF.
**********************************************************************
      TRY.
          cl_fp_ads_util=>render_pdf(
            EXPORTING
              iv_locale       = 'en_US'
*             iv_pq_name      = 'PRINT_QUEUE'
              iv_xml_data     = ls_output_pres
              iv_xdp_layout   = rs_template-xdp_template
              is_options      = VALUE #(
                trace_level = 4 "Use 0 in production environment
              )
            IMPORTING
              ev_trace_string = DATA(lv_trace)
              ev_pdf          = DATA(lv_pdf)
*             ev_pages        = DATA(lv_pages)
          ).

        CATCH cx_fp_ads_util.
          "handle exception
      ENDTRY.

      <fs_opd_dental_pdf>-attachment = lv_pdf.
      <fs_opd_dental_pdf>-mimetype = 'APPLICATION/PDF'.

      CONCATENATE 'Prescription' <fs_opd_dental_pdf>-opd_bill  '.PDF' INTO <fs_opd_dental_pdf>-filename.

      MODIFY ENTITIES OF zhims_i_zdental_pres IN LOCAL MODE
      ENTITY zhims_i_zdental_pres
      UPDATE FIELDS ( attachment mimetype filename  )
      WITH CORRESPONDING #( it_dental )
      REPORTED DATA(report_pdf)
      FAILED DATA(failed_pdf).
    ENDLOOP.

  ENDMETHOD.

  METHOD fetchopd_data.
    READ ENTITIES OF zhims_i_zdental_pres IN LOCAL MODE
      ENTITY zhims_i_zdental_pres ALL FIELDS WITH
      CORRESPONDING #( keys ) RESULT DATA(it_nursing).

    LOOP AT it_nursing INTO DATA(wa_nurse).

      SELECT SINGLE * FROM zvh_opd_bill WHERE opdbill = @wa_nurse-opd_bill INTO @DATA(ls_pat_detl).
      SELECT SINGLE * FROM zopd_nurse_presc WHERE opdbill = @wa_nurse-opd_bill INTO @DATA(ls_nur_detl).

      MODIFY ENTITIES OF zhims_i_zdental_pres IN LOCAL MODE
      ENTITY zhims_i_zdental_pres
      UPDATE FIELDS ( patientname gender patientid opddate doctorname doctorid age ageunit
                      payername )
      WITH VALUE #( ( %key         = wa_nurse-%key
                      %is_draft    = wa_nurse-%is_draft
                      patientname  = ls_pat_detl-patientname
                      gender       = ls_pat_detl-gender
                      patientid    = ls_pat_detl-patientid
                      opddate      = ls_pat_detl-opddate
                      doctorname   = ls_pat_detl-doctorname
                      doctorid     = ls_pat_detl-doctorid
                      age          = ls_pat_detl-age
                      ageunit      = ls_pat_detl-age_unit
                      payername    = ls_pat_detl-payername
*                      phybp        =  ls_nur_detl-bodypres
*                      phytemp      =  ls_nur_detl-bodytemp
*                      phyres       =  ls_nur_detl-resprate
*                      phypulse     =  ls_nur_detl-pulse
*                      phyreh       =  ls_nur_detl-resprate
                  %control  = VALUE #(
                      patientname      = if_abap_behv=>mk-on
                      gender           = if_abap_behv=>mk-on
                      patientid        = if_abap_behv=>mk-on
                      opddate          = if_abap_behv=>mk-on
                      doctorname       = if_abap_behv=>mk-on
                      doctorid         = if_abap_behv=>mk-on
                      age              = if_abap_behv=>mk-on
                      ageunit         = if_abap_behv=>mk-on
                      payername        = if_abap_behv=>mk-on
*                      phybp           = if_abap_behv=>mk-on
*                      phytemp         = if_abap_behv=>mk-on
*                      phyres        = if_abap_behv=>mk-on
*                      phypulse        = if_abap_behv=>mk-on
*                      phyreh       = if_abap_behv=>mk-on

                       ) ) ).
    ENDLOOP.
  ENDMETHOD.

  METHOD sys_datetime.
    READ ENTITIES OF zhims_i_zdental_pres IN LOCAL MODE
      ENTITY zhims_i_zdental_pres ALL FIELDS WITH
      CORRESPONDING #( keys ) RESULT DATA(it_dental).

    TRY.
        DATA(time_zone) = cl_abap_context_info=>get_user_time_zone( ).
      CATCH cx_abap_context_info_error.

    ENDTRY.
    GET TIME STAMP FIELD DATA(systime).

    CONVERT TIME STAMP systime TIME ZONE time_zone INTO TIME DATA(systime_local).
    CONVERT TIME STAMP systime TIME ZONE time_zone INTO DATE DATA(sys_date).

    MODIFY ENTITIES OF zhims_i_zdental_pres IN LOCAL MODE
      ENTITY zhims_i_zdental_pres
      UPDATE FIELDS ( zdate ztime )
      WITH VALUE #( FOR ls_dental IN it_dental (
                                                %key = ls_dental-%key
                                                %is_draft = ls_dental-%is_draft
                                                zdate = sys_date
                                                ztime =  systime_local
                                                %control = VALUE #(
                                                zdate = if_abap_behv=>mk-on
                                                ztime =  if_abap_behv=>mk-on
                                                 ) ) ).
  ENDMETHOD.

  METHOD get_instance_features.

    TRY.
        DATA(lv_user_bp) = cl_abap_context_info=>get_user_business_partner_id( ).
      CATCH cx_abap_context_info_error.
        "handle exception
    ENDTRY.

    SELECT SINGLE * FROM zauth_admin_tab
    WHERE appname = 'DENTAL'
    AND userid = @lv_user_bp
    INTO @DATA(ls_auth).

    READ ENTITIES OF zhims_i_zdental_pres IN LOCAL MODE
      ENTITY zhims_i_zdental_pres
      ALL  FIELDS
      WITH CORRESPONDING #( keys )
      RESULT DATA(it_dental).

    LOOP AT it_dental ASSIGNING FIELD-SYMBOL(<fs_dental>).
      APPEND VALUE #( %tky = <fs_dental>-%tky

*       %field-painscore = COND #( WHEN <fs_dental>-painscreening = 'YES'
*                                   THEN if_abap_behv=>fc-f-mandatory
*                                   ELSE if_abap_behv=>fc-f-read_only )
*       %field-painmanage = COND #( WHEN <fs_dental>-painscreening = 'YES'
*                                   THEN if_abap_behv=>fc-f-mandatory
*                                   ELSE if_abap_behv=>fc-f-read_only )
*       %field-Neckab = COND #( WHEN <fs_urology>-Necktender = 'YES' OR <fs_urology>-Neckthryom = 'YES'
*                               THEN if_abap_behv=>fc-f-mandatory
*                               ELSE if_abap_behv=>fc-f-read_only )

        %field-stay = COND #( WHEN <fs_dental>-hospitalization = 'YES'
                                   THEN if_abap_behv=>fc-f-mandatory
                                   ELSE if_abap_behv=>fc-f-read_only )

        %action-print  = COND #( WHEN <fs_dental>-%is_draft = if_abap_behv=>mk-off AND ls_auth-readflag IS NOT INITIAL
                                         THEN if_abap_behv=>fc-o-enabled
                                         ELSE if_abap_behv=>fc-o-disabled )

         %action-edit  = COND #( WHEN ls_auth-updateflag IS NOT INITIAL
                                   THEN if_abap_behv=>fc-o-enabled
                                   ELSE if_abap_behv=>fc-o-disabled )

        %update = COND #(  WHEN ls_auth-updateflag IS NOT INITIAL
                                   THEN if_abap_behv=>fc-o-enabled
                                   ELSE if_abap_behv=>fc-o-disabled )

       %delete = COND #(  WHEN ls_auth-deleteflag IS NOT INITIAL
                                   THEN if_abap_behv=>fc-o-enabled
                                   ELSE if_abap_behv=>fc-o-disabled )

                                   ) TO result.
    ENDLOOP.
  ENDMETHOD.

  METHOD earlynumbering_cba_med.
    SELECT opdbill, slno, zuid FROM zden_pres_meddt
     FOR ALL ENTRIES IN @entities
     WHERE opdbill = @entities-opd_bill
     AND zuid = @entities-zuid
      INTO TABLE @DATA(lt_tab).
    DATA lv_itemno TYPE zopd_doc_ser-slno.
    DATA(lt_final_keys) = entities.
    DATA lv_ak TYPE zopd_doc_ser-slno.
    LOOP AT lt_final_keys INTO DATA(ls_final_key) .

      SELECT MAX( slno ) FROM zdental_pres_med
       WHERE opd_bill = @ls_final_key-opd_bill
       AND zuid = @ls_final_key-zuid
       INTO @DATA(lv_itemno_db).

      SELECT MAX( slno ) FROM @lt_tab AS itemkeys
       WHERE opdbill = @ls_final_key-opd_bill
       AND zuid = @ls_final_key-zuid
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




        ls_item-opdbill = ls_final_key-opd_bill.
        ls_item-zuid = ls_final_key-zuid.
        APPEND VALUE #( %cid = ls_item-%cid  %is_draft = ls_item-%is_draft %key = ls_item-%key  ) TO mapped-zhims_i_zopd_dental_med.

      ENDLOOP.
      CLEAR : lv_itemno_db.
    ENDLOOP.
  ENDMETHOD.

  METHOD fetchpreviousdata.

    READ ENTITIES OF zhims_i_zdental_pres IN LOCAL MODE
     ENTITY zhims_i_zdental_pres
     ALL FIELDS WITH
     CORRESPONDING #( keys ) RESULT DATA(it_data).

    LOOP AT it_data INTO DATA(wa_data).

      IF it_data[ 1 ]-predata = 'Yes'.

        SELECT patient_id FROM zopd_bill
        FOR ALL ENTRIES IN @keys
          WHERE opd_bill = @keys-opd_bill
          INTO  @DATA(it_pat).
        ENDSELECT.

        SELECT * FROM zdental_pres
        WHERE patientid  = @it_pat
        INTO TABLE @DATA(it_card).

        SORT it_card BY zcreatedat DESCENDING.

        READ TABLE it_card INDEX 1 INTO DATA(ls_card).

***-------------Child -----------------------------*


        READ ENTITIES OF zhims_i_zdental_pres IN LOCAL MODE
        ENTITY zhims_i_zdental_pres BY \_med
        ALL FIELDS
        WITH CORRESPONDING #( keys )
        RESULT DATA(lt_child).


        SELECT * FROM zdental_pres_med
        WHERE opd_bill = @ls_card-opd_bill
        INTO TABLE @DATA(it_item).

        SORT it_item BY slno ASCENDING.

*---------------------------------------Parent --------------------------------------
        MODIFY ENTITIES OF zhims_i_zdental_pres IN LOCAL MODE
    ENTITY zhims_i_zdental_pres
    UPDATE FIELDS ( chiefcomp histprestillness painscreening painscore painmanage medhist famhist sochist
                    currmed el dl cl bl al ar br cr dr er l8 l7 l6 l5 l4 l3 l2 l1
                    r8 r7 r6 r5 r4 r3 r2 r1 c16 c11 c26 c46 c31 c36 oralhygsts stexamin
                     tmjexamin eoexamin fdiagnosis investigation treatment hospitalization
                     stay remarks allergy others fdate zdate ztime )

    WITH VALUE #( ( %key      = wa_data-%key
                    %is_draft = wa_data-%is_draft

      chiefcomp = ls_card-chief_comp
      histprestillness = ls_card-hist_prest_illness
      painscreening    = ls_card-painscreening
      painscore        = ls_card-painscore
      painmanage       = ls_card-painmanage
      medhist = ls_card-med_hist
      famhist = ls_card-fam_hist
      sochist = ls_card-soc_hist
      currmed = ls_card-curr_med
      el = ls_card-el
      dl = ls_card-dl
      cl = ls_card-cl
      bl = ls_card-bl
      al = ls_card-al
      ar = ls_card-ar
      br = ls_card-br
      cr = ls_card-cr
      dr = ls_card-dr
      er = ls_card-er
      l8 = ls_card-l8
      l7 = ls_card-l7
      l6 = ls_card-l6
      l5 = ls_card-l5
      l4 = ls_card-l4
      l3 = ls_card-l3
      l2 = ls_card-l2
      l1 = ls_card-l1
      r8 = ls_card-r8
      r7 = ls_card-r7
      r6 = ls_card-r6
      r5 = ls_card-r5
      r4 = ls_card-r4
      r3 = ls_card-r3
      r2 = ls_card-r2
      r1 = ls_card-r1
      c16 = ls_card-c16
      c11 = ls_card-c11
      c26 = ls_card-c26
      c46 = ls_card-c46
      c31 = ls_card-c31
      c36 = ls_card-c36
      oralhygsts = ls_card-oral_hyg_sts
      stexamin = ls_card-st_examin
      tmjexamin = ls_card-tmj_examin
      eoexamin = ls_card-eo_examin
      fdiagnosis = ls_card-f_diagnosis
      investigation = ls_card-investigation
      treatment    = ls_card-treatment
      hospitalization = ls_card-hospitalization
      stay = ls_card-stay
      remarks = ls_card-remarks
      allergy = ls_card-allergy
      others = ls_card-others
      fdate = ls_card-fdate
      zdate = ls_card-zdate
      ztime = ls_card-ztime

%control  = VALUE #(

chiefcomp         = if_abap_behv=>mk-on
histprestillness  = if_abap_behv=>mk-on
painscreening     = if_abap_behv=>mk-on
painscore         = if_abap_behv=>mk-on
painmanage        = if_abap_behv=>mk-on
medhist           = if_abap_behv=>mk-on
famhist           = if_abap_behv=>mk-on
sochist           = if_abap_behv=>mk-on
currmed           = if_abap_behv=>mk-on
el                = if_abap_behv=>mk-on
dl                = if_abap_behv=>mk-on
cl                = if_abap_behv=>mk-on
bl                = if_abap_behv=>mk-on
al                = if_abap_behv=>mk-on
ar                = if_abap_behv=>mk-on
br                = if_abap_behv=>mk-on
cr                = if_abap_behv=>mk-on
dr                = if_abap_behv=>mk-on
er                = if_abap_behv=>mk-on
l8                = if_abap_behv=>mk-on
l7                = if_abap_behv=>mk-on
l6                = if_abap_behv=>mk-on
l5                = if_abap_behv=>mk-on
l4                = if_abap_behv=>mk-on
l3                = if_abap_behv=>mk-on
l2                = if_abap_behv=>mk-on
l1                = if_abap_behv=>mk-on
r8                = if_abap_behv=>mk-on
r7                = if_abap_behv=>mk-on
r6                = if_abap_behv=>mk-on
r5                = if_abap_behv=>mk-on
r4                = if_abap_behv=>mk-on
r3                = if_abap_behv=>mk-on
r2                = if_abap_behv=>mk-on
r1                = if_abap_behv=>mk-on
c16               = if_abap_behv=>mk-on
c11               = if_abap_behv=>mk-on
c26               = if_abap_behv=>mk-on
c46               = if_abap_behv=>mk-on
c31               = if_abap_behv=>mk-on
c36               = if_abap_behv=>mk-on
oralhygsts        = if_abap_behv=>mk-on
stexamin          = if_abap_behv=>mk-on
tmjexamin         = if_abap_behv=>mk-on
eoexamin          = if_abap_behv=>mk-on
fdiagnosis        = if_abap_behv=>mk-on
investigation     = if_abap_behv=>mk-on
treatment         = if_abap_behv=>mk-on
hospitalization   = if_abap_behv=>mk-on
stay              = if_abap_behv=>mk-on
remarks           = if_abap_behv=>mk-on
allergy           = if_abap_behv=>mk-on
others            = if_abap_behv=>mk-on
fdate             = if_abap_behv=>mk-on
zdate             = if_abap_behv=>mk-on
ztime             = if_abap_behv=>mk-on

 ) ) ).
**-----------------------------WORKING CODE -------------------------------------------*

        LOOP AT it_item INTO DATA(ls_item).
          READ TABLE lt_child INTO DATA(ls_child) WITH KEY opdbill = ls_item-opd_bill.

          ls_child-%is_draft  = '01'.
          ls_child-zuid      = wa_data-zuid.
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

        MODIFY ENTITIES OF zhims_i_zdental_pres IN LOCAL MODE
          ENTITY zhims_i_zdental_pres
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
