CLASS lhc_zhims_i_emr_med_post_med DEFINITION INHERITING FROM cl_abap_behavior_handler.

  PRIVATE SECTION.

    METHODS moleculenamepost FOR DETERMINE ON MODIFY
      IMPORTING keys FOR zhims_i_emr_med_post_med~moleculenamepost.



ENDCLASS.

CLASS lhc_zhims_i_emr_med_post_med IMPLEMENTATION.

  METHOD moleculenamepost.
    READ ENTITIES OF zhims_i_emr_med_int_ast IN LOCAL MODE
  ENTITY zhims_i_emr_med_post_med
  ALL FIELDS WITH CORRESPONDING #( keys )
  RESULT DATA(it_emr_post_med).

    LOOP AT it_emr_post_med INTO DATA(ls_emr_post_med).

      SELECT SINGLE * FROM zvh_dis_summ_drug
      WHERE upper( productstatus ) = @ls_emr_post_med-drug
      AND upper( maktx ) = @ls_emr_post_med-zmaktx
      AND matnr = @ls_emr_post_med-zmatnr
      INTO @DATA(ls_drug).

      MODIFY ENTITIES OF zhims_i_emr_med_int_ast IN LOCAL MODE
           ENTITY zhims_i_emr_med_post_med
           UPDATE FIELDS ( molecule )
           WITH VALUE #( (
                              %key        = ls_emr_post_med-%key
                              %is_draft   = ls_emr_post_med-%is_draft
*                           zmatnr      = ls_drug-Matnr
*                           zmaktx      = ls_drug-Maktx
                              molecule    = ls_drug-moleculedes
                              %control = VALUE #(

*                           zmatnr     = if_abap_behv=>mk-on
*                           zmaktx     = if_abap_behv=>mk-on
                              molecule   = if_abap_behv=>mk-on
                        ) ) ) .

    ENDLOOP.
  ENDMETHOD.


ENDCLASS.

CLASS lhc_zhims_i_emr_med_pre_med DEFINITION INHERITING FROM cl_abap_behavior_handler.

  PRIVATE SECTION.

    METHODS moleculename FOR DETERMINE ON MODIFY
      IMPORTING keys FOR zhims_i_emr_med_pre_med~moleculename.

ENDCLASS.

CLASS lhc_zhims_i_emr_med_pre_med IMPLEMENTATION.

  METHOD moleculename.
    READ ENTITIES OF zhims_i_emr_med_int_ast IN LOCAL MODE
    ENTITY zhims_i_emr_med_pre_med
    ALL FIELDS WITH CORRESPONDING #( keys )
    RESULT DATA(it_emr_pre_med).

    LOOP AT it_emr_pre_med INTO DATA(ls_emr_pre_med).

      SELECT SINGLE * FROM zvh_dis_summ_drug
      WHERE upper( productstatus ) = @ls_emr_pre_med-drug
      AND upper( maktx ) = @ls_emr_pre_med-zmaktx
      AND matnr = @ls_emr_pre_med-zmatnr
      INTO @DATA(ls_drug).

      MODIFY ENTITIES OF zhims_i_emr_med_int_ast IN LOCAL MODE
           ENTITY zhims_i_emr_med_pre_med
           UPDATE FIELDS ( molecule )
           WITH VALUE #( (
                              %key        = ls_emr_pre_med-%key
                              %is_draft   = ls_emr_pre_med-%is_draft
*                           zmatnr      = ls_drug-Matnr
*                           zmaktx      = ls_drug-Maktx
                              molecule    = ls_drug-moleculedes
                              %control = VALUE #(

*                           zmatnr     = if_abap_behv=>mk-on
*                           zmaktx     = if_abap_behv=>mk-on
                              molecule   = if_abap_behv=>mk-on
                        ) ) ) .

    ENDLOOP.
  ENDMETHOD.

ENDCLASS.

CLASS lhc_zhims_i_emr_med_int_ast DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.

    METHODS get_instance_authorizations FOR INSTANCE AUTHORIZATION
      IMPORTING keys REQUEST requested_authorizations FOR zhims_i_emr_med_int_ast RESULT result.
    METHODS get_instance_features FOR INSTANCE FEATURES
      IMPORTING keys REQUEST requested_features FOR zhims_i_emr_med_int_ast RESULT result.

    METHODS get_global_authorizations FOR GLOBAL AUTHORIZATION
      IMPORTING REQUEST requested_authorizations FOR zhims_i_emr_med_int_ast RESULT result.
    METHODS data_determination FOR DETERMINE ON MODIFY
      IMPORTING keys FOR zhims_i_emr_med_int_ast~data_determination.
    "! result
    METHODS print FOR MODIFY
      IMPORTING keys FOR ACTION zhims_i_emr_med_int_ast~print RESULT result.
    METHODS earlynumbering_cba_postmed FOR NUMBERING
      IMPORTING entities FOR CREATE zhims_i_emr_med_int_ast\_postmed.

    METHODS earlynumbering_cba_premed FOR NUMBERING
      IMPORTING entities FOR CREATE zhims_i_emr_med_int_ast\_premed.
*    METHODS earlynumbering_cba_postmed FOR NUMBERING
*      IMPORTING entities FOR CREATE zhims_i_emr_med_int_ast\_postmed.
*    METHODS earlynumbering_cba_premed FOR NUMBERING
*      IMPORTING entities FOR CREATE zhims_i_emr_med_int_ast\_premed.
    METHODS earlynumbering_create FOR NUMBERING
      IMPORTING entities FOR CREATE zhims_i_emr_med_int_ast.



    CONSTANTS: c_min TYPE i VALUE 10000000,
               c_max TYPE i VALUE 19999999.



    DATA:
mv_use_dest_srv TYPE abap_boolean.
    METHODS:

      __json2abap
        IMPORTING
          ir_input_data TYPE data
        CHANGING
          cr_abap_data  TYPE data.

ENDCLASS.

CLASS lhc_zhims_i_emr_med_int_ast IMPLEMENTATION.

  METHOD get_instance_authorizations.
  ENDMETHOD.

  METHOD get_instance_features.
    TRY.
        DATA(lv_user_bp) = cl_abap_context_info=>get_user_business_partner_id( ).
      CATCH cx_abap_context_info_error.
        ""handle exception
    ENDTRY.
    SELECT SINGLE * FROM zauth_admin_tab
    WHERE appname = 'EMRMEDINT'
    AND userid = @lv_user_bp
    INTO @DATA(ls_auth).

    READ ENTITIES OF zhims_i_emr_med_int_ast IN LOCAL MODE
   ENTITY zhims_i_emr_med_int_ast  ALL FIELDS WITH
    CORRESPONDING #( keys )
   RESULT DATA(int_treat)
    FAILED DATA(int_treat_read_failed).

    LOOP AT int_treat INTO DATA(ls_treat).

      SELECT SINGLE * FROM zemr_med_int_ast WHERE

      patientid = @ls_treat-patientid
      AND emrno = @ls_treat-emrno
      INTO @DATA(medintdb).
      APPEND VALUE #(
    %tky = ls_treat-%tky


   %action-edit  = COND #( WHEN  ls_auth-updateflag = abap_true
                                   OR medintdb IS INITIAL
                                   THEN if_abap_behv=>fc-o-enabled
                                   ELSE if_abap_behv=>fc-o-disabled )
   %update = COND #(  WHEN  ls_auth-updateflag = abap_true
                                   OR medintdb IS INITIAL
                                   THEN if_abap_behv=>fc-o-enabled
                                   ELSE if_abap_behv=>fc-o-disabled )
   %delete = COND #(  WHEN  ls_auth-deleteflag = abap_true
                                   OR medintdb IS INITIAL
                                   THEN if_abap_behv=>fc-o-enabled
                                   ELSE if_abap_behv=>fc-o-disabled )
    ) TO result.
    ENDLOOP.

  ENDMETHOD.

  METHOD get_global_authorizations.
    TRY.
        DATA(lv_user_bp) = cl_abap_context_info=>get_user_business_partner_id( ).
      CATCH cx_abap_context_info_error.
        ""handle exception
    ENDTRY.
    SELECT SINGLE * FROM zauth_admin_tab
    WHERE appname = 'EMRMEDINT'
    AND userid = @lv_user_bp
    INTO @DATA(ls_auth).
    IF requested_authorizations-%create = if_abap_behv=>mk-on.
      IF ls_auth-createflag = abap_true.
        result-%create =  if_abap_behv=>auth-allowed.
      ELSE.
        result-%create =  if_abap_behv=>auth-unauthorized .
      ENDIF.
    ENDIF.

  ENDMETHOD.

  METHOD data_determination.

    DATA: mapped_resp   TYPE RESPONSE FOR MAPPED zhims_i_emr_med_int_ast,
          failed_resp   TYPE RESPONSE FOR FAILED zhims_i_emr_med_int_ast,
          reported_resp TYPE RESPONSE FOR REPORTED zhims_i_emr_med_int_ast.

    DATA(sys_date) = cl_abap_context_info=>get_system_date( ).
    TRY.
        DATA(time_zone) = cl_abap_context_info=>get_user_time_zone( ).
      CATCH cx_abap_context_info_error.
        "handle exception
    ENDTRY.
    GET TIME STAMP FIELD DATA(systime).
    CONVERT TIME STAMP systime TIME ZONE time_zone INTO TIME DATA(systime_local).


    READ ENTITIES OF zhims_i_emr_med_int_ast IN LOCAL MODE
    ENTITY zhims_i_emr_med_int_ast  ALL FIELDS WITH
     CORRESPONDING #( keys )
    RESULT DATA(int_treat)
     FAILED DATA(int_treat_read_failed).


    MODIFY ENTITIES OF zhims_i_emr_med_int_ast IN LOCAL MODE
   ENTITY zhims_i_emr_med_int_ast

   UPDATE
   FIELDS ( zdate ztime ) WITH
     VALUE #( FOR emr IN int_treat (

                   %key = emr-%key
                   %is_draft = emr-%is_draft
                   patientid = emr-patientid
                   emrno = emr-emrno
                   zdate = sys_date
                   ztime = systime_local

                %control = VALUE #(

                   zdate    = if_abap_behv=>mk-on
                   ztime    = if_abap_behv=>mk-on
                  ) ) )

     MAPPED mapped_resp
     FAILED failed_resp
     REPORTED  reported_resp.
  ENDMETHOD.

  METHOD earlynumbering_create.
    SELECT SINGLE FROM zemr_med_int_ast FIELDS MAX( emrno ) INTO @DATA(id_max).
    SELECT SINGLE FROM zemr_med_intdt FIELDS MAX( emrno ) INTO @DATA(id_max1).
    LOOP AT entities INTO DATA(entity).

      IF id_max IS INITIAL AND id_max1 IS INITIAL.
        id_max = c_min.
      ELSEIF id_max IS INITIAL AND id_max1 IS NOT INITIAL.
        id_max =  id_max1 + 1.
      ELSE.
        IF entity-%is_draft = if_abap_behv=>mk-on.
          IF id_max1 IS NOT INITIAL AND id_max1 GT id_max.
            id_max = id_max1.
            id_max += 1.
          ELSE.
            id_max += 1.
          ENDIF.
        ELSE.
          id_max += 1.
        ENDIF.
      ENDIF.
*
      entity-emrno = id_max.

      APPEND CORRESPONDING #( entity ) TO mapped-zhims_i_emr_med_int_ast.


    ENDLOOP.

  ENDMETHOD.



  METHOD earlynumbering_cba_premed.

    SELECT patient_id  AS patid, itemno AS item_no FROM zemr_med_medpdt
      FOR ALL ENTRIES IN @entities
      WHERE patient_id = @entities-patientid
         INTO TABLE @DATA(lt_tab).

    DATA(lt_final_keys) = entities.

    LOOP AT lt_final_keys INTO DATA(ls_final_key) .

      SELECT MAX( item_no ) FROM @lt_tab AS itemkeys
       WHERE patid = @ls_final_key-patientid
       INTO @DATA(lv_slno1).

      SORT : ls_final_key-%target BY itemno ASCENDING.
      LOOP AT ls_final_key-%target INTO DATA(ls_item1).

        lv_slno1 += 1.
        ls_item1-itemno = lv_slno1.
        ls_item1-patient_id = ls_final_key-patientid.
        APPEND VALUE #( %cid = ls_item1-%cid %is_draft = ls_item1-%is_draft %key = ls_item1-%key )
        TO mapped-zhims_i_emr_med_pre_med.

      ENDLOOP.


    ENDLOOP.
  ENDMETHOD.

  METHOD earlynumbering_cba_postmed.
    SELECT patient_id  AS patid, itemno AS item_no FROM zemr_med_medcdt
        FOR ALL ENTRIES IN @entities
        WHERE patient_id = @entities-patientid
           INTO TABLE @DATA(lt_tab).

    DATA(lt_final_keys) = entities.

    LOOP AT lt_final_keys INTO DATA(ls_final_key) .

      SELECT MAX( item_no ) FROM @lt_tab AS itemkeys
       WHERE patid = @ls_final_key-patientid
       INTO @DATA(lv_slno1).

      SORT : ls_final_key-%target BY itemno ASCENDING.
      LOOP AT ls_final_key-%target INTO DATA(ls_item1).

        lv_slno1 += 1.
        ls_item1-itemno = lv_slno1.
        ls_item1-patient_id = ls_final_key-patientid.
        APPEND VALUE #( %cid = ls_item1-%cid %is_draft = ls_item1-%is_draft %key = ls_item1-%key )
        TO mapped-zhims_i_emr_med_post_med.

      ENDLOOP.


    ENDLOOP.
  ENDMETHOD.

  METHOD print.
    TYPES: BEGIN OF st_premed,
             slno     TYPE int4,
             premed   TYPE  zemr_med_pre_med-molecule,
             predose  TYPE zemr_med_pre_med-dose,
             preroute TYPE zemr_med_pre_med-route,
             prefrq   TYPE zemr_med_pre_med-freq_time,
             predate  TYPE zemr_med_pre_med-last_dose_d,
             pretime  TYPE zemr_med_pre_med-last_dose_t,
             preaddm  TYPE zemr_med_pre_med-on_add,
             precon   TYPE zemr_med_pre_med-ndose,
           END OF st_premed.
    TYPES: BEGIN OF st_postmed,
             postslno  TYPE int4,
             postmed   TYPE  zemr_med_po_medc-molecule,
             postdose  TYPE zemr_med_po_medc-dose,
             postroute TYPE zemr_med_po_medc-route,
             postfrq   TYPE zemr_med_po_medc-freq_time,
             postdate  TYPE zemr_med_po_medc-zdate,
             posttime  TYPE zemr_med_po_medc-ztime,
             postdoc   TYPE zemr_med_po_medc-doctor_name,
           END OF st_postmed.

    DATA: lt_premed  TYPE TABLE OF st_premed,
          wa_premed  TYPE st_premed,
          lt_postmed TYPE TABLE OF st_postmed,
          wa_postmed TYPE st_postmed.

    TYPES: BEGIN OF st_xml,
             patname     TYPE zemr_med_int_ast-patname,
             age         TYPE c LENGTH 40,
             sex         TYPE zemr_med_int_ast-gender,
             addrs       TYPE zemr_med_int_ast-zadd,
             uhid        TYPE zemr_med_int_ast-patientid,
             brby        TYPE zemr_med_int_ast-brought,
             relation    TYPE zemr_med_int_ast-rel,
             phone       TYPE zemr_med_int_ast-rel_phone,
             doctor      TYPE zemr_med_int_ast-attend_doc,
             admdoc1     TYPE zemr_med_int_ast-adm_und1,
             admdoc2     TYPE zemr_med_int_ast-adm_und2,
             admdoc3     TYPE zemr_med_int_ast-adm_und3,
             admdoc4     TYPE zemr_med_int_ast-adm_und4,
             chiefttext  TYPE c LENGTH 40,
             chiefvalue  TYPE zemr_med_int_ast-chief_comp,
             preltext    TYPE c LENGTH 40,
             prevalue    TYPE zemr_med_int_ast-present_history,
             pasttext    TYPE c LENGTH 60,
             pastvalue   TYPE zemr_med_int_ast-past_history,
             familytext  TYPE c LENGTH 40,
             familyvalue TYPE zemr_med_int_ast-family_history,
             alergytext  TYPE c LENGTH 40,
             alergyvalue TYPE zemr_med_int_ast-allergy_to,
             obgtext     TYPE c LENGTH 40,
             obgvalue    TYPE zemr_med_int_ast-gynec_history,
             pulse       TYPE zemr_med_int_ast-pulse_rate,
             temp        TYPE zemr_med_int_ast-ztemp,
             rr          TYPE zemr_med_int_ast-rr,
             bp          TYPE zemr_med_int_ast-bp,
             orf         TYPE c LENGTH 40,
             spo2        TYPE zemr_med_int_ast-spo2,
             cbg         TYPE zemr_med_int_ast-cbg,
             lmp         TYPE zemr_med_int_ast-lmp,
             painscore   TYPE zemr_med_int_ast-pain_scr,
             cardsys     TYPE zemr_med_int_ast-cvs,
             repsys      TYPE zemr_med_int_ast-rs,
             airways     TYPE zemr_med_int_ast-airway,
             abdomn      TYPE zemr_med_int_ast-abdomen,
             cns         TYPE zemr_med_int_ast-cns,
             gcs         TYPE zemr_med_int_ast-gcs,
             pupils      TYPE zemr_med_int_ast-pupils,
             pfdiago     TYPE zemr_med_int_ast-prov_diagnosis,
             lastfood    TYPE zemr_med_int_ast-food_taken,
             invecg      TYPE zemr_med_int_ast-ecg,
             invelec     TYPE zemr_med_int_ast-electrolyte,
             invcbg      TYPE zemr_med_int_ast-cbg_i,
             invblg      TYPE zemr_med_int_ast-blood_gases,
             invhcg      TYPE zemr_med_int_ast-hcg,
             invchst     TYPE zemr_med_int_ast-chest,
             invtrop     TYPE zemr_med_int_ast-trop_i,
             invcbc      TYPE zemr_med_int_ast-cbc,
             invoth      TYPE zemr_med_int_ast-other,
             disposition TYPE zemr_med_int_ast-disposition,
             row21       TYPE STANDARD TABLE OF st_premed WITH NON-UNIQUE DEFAULT KEY,
             row51       TYPE STANDARD TABLE OF st_postmed WITH NON-UNIQUE DEFAULT KEY,
           END OF st_xml.

    DATA: wa_xml TYPE st_xml.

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
    DATA: rs_form_rcpt TYPE ty_form_body.
    DATA: rs_template TYPE ty_template_body.
    DATA: rs_template_rcpt TYPE ty_template_body.

    DATA: e_months TYPE i,
          e_days   TYPE i,
          e_years  TYPE i,
          e_year   TYPE string,
          e_month  TYPE string,
          e_day    TYPE string.

    DATA(sys_date) = cl_abap_context_info=>get_system_date( ).

    READ ENTITIES OF zhims_i_emr_med_int_ast IN LOCAL MODE
    ENTITY zhims_i_emr_med_int_ast
    ALL FIELDS
    WITH CORRESPONDING #(  keys )
    RESULT DATA(it_emr_med_int_ast).

    READ ENTITIES OF zhims_i_emr_med_int_ast IN LOCAL MODE
    ENTITY zhims_i_emr_med_int_ast BY \_premed
    ALL FIELDS
    WITH CORRESPONDING #( it_emr_med_int_ast )
    RESULT DATA(it_emr_premed_int_ast).

    READ ENTITIES OF zhims_i_emr_med_int_ast IN LOCAL MODE
    ENTITY zhims_i_emr_med_int_ast BY \_postmed
    ALL FIELDS
    WITH CORRESPONDING #( it_emr_med_int_ast )
    RESULT DATA(it_emr_postmed_int_ast).

    LOOP AT it_emr_med_int_ast ASSIGNING FIELD-SYMBOL(<fs_emr_med_int_ast_pdf>).
      wa_xml-patname = <fs_emr_med_int_ast_pdf>-patname.
*      wa_xml-age         = <fs_emr_med_int_ast_pdf>-age.
      SELECT SINGLE *
             FROM zpatient_reg
             WHERE customerid EQ @<fs_emr_med_int_ast_pdf>-patientid INTO  @DATA(wa_pat_reg).

      DATA(obj_class) = NEW zdate_to_age(  ).
      obj_class->date_to_age( EXPORTING i_from_date = wa_pat_reg-zdob i_to_date = sys_date IMPORTING e_age_years = e_years e_age_months = e_months e_age_days = e_days ).

      e_year = e_years.
      e_month = e_months.
      e_day = e_days.
      IF e_year IS INITIAL OR e_month IS INITIAL.
        CONCATENATE e_day 'Days' INTO wa_xml-age SEPARATED BY space.
      ELSEIF e_year IS INITIAL.
        CONCATENATE e_month 'Months' e_day 'Days' INTO wa_xml-age SEPARATED BY space.
      ELSE.
        CONCATENATE e_year 'Years' e_month 'Months' e_day 'Days' INTO wa_xml-age SEPARATED BY space.

      ENDIF.

      wa_xml-sex        = <fs_emr_med_int_ast_pdf>-gender.
      wa_xml-addrs = <fs_emr_med_int_ast_pdf>-zadd.
      wa_xml-uhid      = <fs_emr_med_int_ast_pdf>-patientid.
      wa_xml-brby     = <fs_emr_med_int_ast_pdf>-brought.
      wa_xml-relation = <fs_emr_med_int_ast_pdf>-rel.
      wa_xml-phone       = <fs_emr_med_int_ast_pdf>-rel_phone.
      wa_xml-doctor      = <fs_emr_med_int_ast_pdf>-attend_doc.
      wa_xml-admdoc1   = <fs_emr_med_int_ast_pdf>-adm_und1.
      wa_xml-admdoc2     = <fs_emr_med_int_ast_pdf>-adm_und2.
      wa_xml-admdoc3     = <fs_emr_med_int_ast_pdf>-adm_und3.
      wa_xml-admdoc4     =  <fs_emr_med_int_ast_pdf>-adm_und4.
      wa_xml-chiefttext  = 'Chief Complains:'.
      wa_xml-chiefvalue  = <fs_emr_med_int_ast_pdf>-chief_comp.
      wa_xml-preltext  = 'History of Present illness:'.
      wa_xml-prevalue    = <fs_emr_med_int_ast_pdf>-present_history.
      wa_xml-pasttext   = 'History of Past illness: HTN/DM/COPD/Others'.
      wa_xml-pastvalue   = <fs_emr_med_int_ast_pdf>-past_history.
      wa_xml-familytext  = 'Family History'.
      wa_xml-familyvalue = <fs_emr_med_int_ast_pdf>-family_history.
      wa_xml-alergytext  = 'Allergy To drugs/food if present'.
      wa_xml-alergyvalue = <fs_emr_med_int_ast_pdf>-allergy_to.
      wa_xml-obgtext     = 'Obstetrics/Gynecology History'.
      wa_xml-obgvalue    = <fs_emr_med_int_ast_pdf>-gynec_history.
      wa_xml-pulse    =   <fs_emr_med_int_ast_pdf>-pulse_rate.
      wa_xml-temp        =   <fs_emr_med_int_ast_pdf>-ztemp.
      wa_xml-rr          =   <fs_emr_med_int_ast_pdf>-rr.
      wa_xml-bp          =   <fs_emr_med_int_ast_pdf>-bp.
      wa_xml-orf         =   'Other Relevent findings'.
      wa_xml-spo2        =   <fs_emr_med_int_ast_pdf>-spo2.
      wa_xml-cbg         =   <fs_emr_med_int_ast_pdf>-cbg.
      wa_xml-lmp         =   <fs_emr_med_int_ast_pdf>-lmp.
      wa_xml-painscore   =   <fs_emr_med_int_ast_pdf>-pain_scr.
      wa_xml-cardsys     =   <fs_emr_med_int_ast_pdf>-cvs.
      wa_xml-repsys      =   <fs_emr_med_int_ast_pdf>-rs.
      wa_xml-airways     =   <fs_emr_med_int_ast_pdf>-airway.
      wa_xml-abdomn      =   <fs_emr_med_int_ast_pdf>-abdomen.
      wa_xml-cns         =   <fs_emr_med_int_ast_pdf>-cns.
      wa_xml-gcs         =   <fs_emr_med_int_ast_pdf>-gcs.
      wa_xml-pupils      =   <fs_emr_med_int_ast_pdf>-pupils.
      wa_xml-pfdiago     =   <fs_emr_med_int_ast_pdf>-prov_diagnosis.
      wa_xml-lastfood    =   <fs_emr_med_int_ast_pdf>-food_taken.
      wa_xml-invecg      =   <fs_emr_med_int_ast_pdf>-ecg.
      wa_xml-invelec     =   <fs_emr_med_int_ast_pdf>-electrolyte.
      wa_xml-invcbg      =   <fs_emr_med_int_ast_pdf>-cbg_i.
      wa_xml-invblg      =   <fs_emr_med_int_ast_pdf>-blood_gases.
      wa_xml-invhcg      =   <fs_emr_med_int_ast_pdf>-hcg.
      wa_xml-invchst     =   <fs_emr_med_int_ast_pdf>-chest.
      wa_xml-invtrop     =   <fs_emr_med_int_ast_pdf>-trop_i.
      wa_xml-invcbc      =   <fs_emr_med_int_ast_pdf>-cbc.
      wa_xml-invoth      =   <fs_emr_med_int_ast_pdf>-other.
      wa_xml-disposition =   <fs_emr_med_int_ast_pdf>-disposition.

    ENDLOOP.

    LOOP AT it_emr_premed_int_ast ASSIGNING FIELD-SYMBOL(<fs_emr_premed_int_ast>).
*      wa_premed-premed = <fs_emr_premed_int_ast>-molecule.
      wa_premed-slno      = sy-tabix.
*      wa_premed-slno      =  |{ wa_premed-slno ALPHA = OUT }|.
      wa_premed-premed    = <fs_emr_premed_int_ast>-molecule.
      wa_premed-predose   =  <fs_emr_premed_int_ast>-dose.
      wa_premed-preroute  = <fs_emr_premed_int_ast>-route.
      wa_premed-prefrq    = <fs_emr_premed_int_ast>-freq_time.
      wa_premed-predate   = <fs_emr_premed_int_ast>-last_dose_d.
      wa_premed-pretime   = <fs_emr_premed_int_ast>-last_dose_t.
      wa_premed-preaddm   = <fs_emr_premed_int_ast>-on_add.
      wa_premed-precon    = <fs_emr_premed_int_ast>-ndose.

      APPEND wa_premed TO lt_premed.
      CLEAR: wa_premed.
    ENDLOOP.
    MOVE-CORRESPONDING lt_premed TO wa_xml-row21.

    LOOP AT it_emr_postmed_int_ast ASSIGNING FIELD-SYMBOL(<fs_emr_postmed_int_ast>).
*      wa_postmed-postmed = <fs_emr_postmed_int_ast>-molecule.
      wa_postmed-postslno  = sy-tabix.
*      wa_postmed-postslno  = |{ wa_postmed-postslno ALPHA = OUT }|.
      wa_postmed-postmed   = <fs_emr_postmed_int_ast>-molecule.
      wa_postmed-postdose  = <fs_emr_postmed_int_ast>-dose.
      wa_postmed-postroute = <fs_emr_postmed_int_ast>-route.
      wa_postmed-postfrq   = <fs_emr_postmed_int_ast>-freq_time.
      wa_postmed-postdate  = <fs_emr_postmed_int_ast>-zdate.
      wa_postmed-posttime  = <fs_emr_postmed_int_ast>-ztime.
      wa_postmed-postdoc   = <fs_emr_postmed_int_ast>-doctor_name.

      APPEND wa_postmed TO lt_postmed.
      CLEAR: wa_postmed.
    ENDLOOP.
    MOVE-CORRESPONDING lt_postmed TO wa_xml-row51.


    DATA: ls_cookies_rcpt TYPE if_web_http_request=>cookies .
    DATA: base64encoder_rcpt TYPE REF TO cl_web_http_utility.
    DATA(demo_mode) = abap_false.

    DATA http_header_fields  TYPE if_web_http_request=>name_value_pairs  .
    DATA tpuser TYPE string.
    DATA tppassword TYPE string.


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
    "uncomment the following line for console output; prerequisite: code snippet is implementation of if_oo_adt_classrun~main



**********************************************************************
*                           Call Adobe Form
**********************************************************************

    TRY.
        "create http destination by url; API endpoint for API sandbox
        DATA(lo_http_destination2_rcpt) =
          cl_http_destination_provider=>create_by_url( 'https://adsrestapi-formsprocessing.cfapps.us10.hana.ondemand.com/v1/forms/ZMEDICINE_INTIAL_ASSESSMENT' ).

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
              cr_abap_data  = rs_form_rcpt
          ).

        ENDIF.
      CATCH cx_http_dest_provider_error cx_web_http_client_error cx_web_message_error.
        "error handling
    ENDTRY.


    TRY.
        "create http destination by url; API endpoint for API sandbox
        DATA(lo_http_destination3_rcpt) =
          cl_http_destination_provider=>create_by_url( 'https://adsrestapi-formsprocessing.cfapps.us10.hana.ondemand.com/v1/forms/ZMEDICINE_INTIAL_ASSESSMENT/templates/ZMEDICINE_INTIAL_ASSESSMENT' ).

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
          cr_abap_data  = rs_template_rcpt
      ).
    ENDIF.

    DATA: lo_xml_conv2 TYPE REF TO cl_sxml_string_writer.

    lo_xml_conv2 = cl_sxml_string_writer=>create( type = if_sxml=>co_xt_xml10 ).

    CALL TRANSFORMATION zyemr_med_int_assement_t SOURCE root = wa_xml  RESULT XML lo_xml_conv2.
*    CALL TRANSFORMATION zipd_summ_dischar SOURCE root = wa_dis_chrg_summ  RESULT XML lo_xml_conv2.

    DATA(ls_output2) = lo_xml_conv2->get_output(  ).

    TRY.
        cl_fp_ads_util=>render_pdf(
          EXPORTING
            iv_locale       = 'en_US'
*           iv_pq_name      = 'PRINT_QUEUE'
            iv_xml_data     = ls_output2
            iv_xdp_layout   = rs_template_rcpt-xdp_template
            is_options      = VALUE #(
              trace_level = 2 "Use 0 in production environment
            )
          IMPORTING
            ev_trace_string = DATA(lv_trace_rcpt)
            ev_pdf          = DATA(lv_pdf_rcpt)
        ).

      CATCH cx_fp_ads_util.
        "handle exception
    ENDTRY.

    <fs_emr_med_int_ast_pdf>-attachment = lv_pdf_rcpt.
    <fs_emr_med_int_ast_pdf>-mimetype = 'APPLICATION/PDF'.

    CONCATENATE <fs_emr_med_int_ast_pdf>-patientid '.PDF' INTO <fs_emr_med_int_ast_pdf>-filename.

    MODIFY ENTITIES OF zhims_i_emr_med_int_ast IN LOCAL MODE
    ENTITY zhims_i_emr_med_int_ast
    UPDATE FIELDS (  attachment mimetype filename )
    WITH CORRESPONDING #( it_emr_med_int_ast )
    REPORTED DATA(report_pdf)
    FAILED DATA(failed_pdf).

*    "Read changed data for action result
    READ ENTITIES OF zhims_i_emr_med_int_ast IN LOCAL MODE
    ENTITY zhims_i_emr_med_int_ast
    ALL FIELDS WITH
    CORRESPONDING #( keys )
    RESULT DATA(dis).

    result = VALUE #( FOR diss IN dis
             ( %tky   = diss-%tky
               %param = diss ) ).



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

ENDCLASS.
