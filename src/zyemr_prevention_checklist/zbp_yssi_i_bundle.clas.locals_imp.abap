CLASS lhc_bundle DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.

    METHODS get_instance_features FOR INSTANCE FEATURES
      IMPORTING keys REQUEST requested_features FOR bundle RESULT result.

    METHODS get_instance_authorizations FOR INSTANCE AUTHORIZATION
      IMPORTING keys REQUEST requested_authorizations FOR bundle RESULT result.

    METHODS get_global_authorizations FOR GLOBAL AUTHORIZATION
      IMPORTING REQUEST requested_authorizations FOR bundle RESULT result.

    METHODS setpredefined_data FOR DETERMINE ON MODIFY
      IMPORTING keys FOR bundle~setpredefined_data.

    METHODS print_form FOR MODIFY
      IMPORTING keys FOR ACTION bundle~print_form RESULT result.

    METHODS:  __json2abap
      IMPORTING
        ir_input_data TYPE data
      CHANGING
        cr_abap_data  TYPE data.

ENDCLASS.

CLASS lhc_bundle IMPLEMENTATION.

  METHOD get_instance_features.
*    TRY.
*        DATA(lv_user_bp) = cl_abap_context_info=>get_user_business_partner_id( ).
*      CATCH cx_abap_context_info_error.
*        "handle exception
*    ENDTRY.
*
*    SELECT SINGLE * FROM zauth_admin_tab
*    WHERE appname = 'SSI_BUNDLE'
*    AND userid = @lv_user_bp
*    INTO @DATA(ls_auth_seritem).
*
*    READ ENTITIES OF zyssi_i_bundle IN LOCAL MODE
*     ENTITY bundle ALL FIELDS WITH
*     CORRESPONDING #( keys ) RESULT DATA(it_bundle).
*
*    LOOP AT it_bundle ASSIGNING FIELD-SYMBOL(<fs_bundle>).
*
*      APPEND VALUE #(
*   %tky = <fs_bundle>-%tky
*
*  %action-edit  = COND #( WHEN ls_auth_seritem-updateflag IS NOT INITIAL
*                                  THEN if_abap_behv=>fc-o-enabled
*                                  ELSE if_abap_behv=>fc-o-disabled )
*   %action-print_form  = COND #( WHEN <fs_bundle>-%is_draft = if_abap_behv=>mk-off AND ls_auth_seritem-readflag IS NOT INITIAL
*                                  THEN if_abap_behv=>fc-o-enabled
*                                  ELSE if_abap_behv=>fc-o-disabled )
*  %delete = COND #(  WHEN ls_auth_seritem-deleteflag IS NOT INITIAL
*                                  THEN if_abap_behv=>fc-o-enabled
*                                  ELSE if_abap_behv=>fc-o-disabled )
*   ) TO result.
*
*    ENDLOOP.
  ENDMETHOD.

  METHOD get_instance_authorizations.
  ENDMETHOD.

  METHOD get_global_authorizations.
*    TRY.
*        DATA(lv_user_bp) = cl_abap_context_info=>get_user_business_partner_id( ).
*      CATCH cx_abap_context_info_error.
*        ""handle exception
*    ENDTRY.
*    SELECT SINGLE * FROM zauth_admin_tab
*    WHERE appname = 'SSI_BUNDLE'
*    AND userid = @lv_user_bp
*    INTO @DATA(ls_auth).
*
*    IF requested_authorizations-%create = if_abap_behv=>mk-on.
*      IF ls_auth-createflag = abap_true.
*        result-%create =  if_abap_behv=>auth-allowed.
*      ELSE.
*        result-%create =  if_abap_behv=>auth-unauthorized .
*      ENDIF.
*    ENDIF.
  ENDMETHOD.

  METHOD setpredefined_data.

    TRY.
        DATA(time_zone) = cl_abap_context_info=>get_user_time_zone( ).
      CATCH cx_abap_context_info_error.
        "handle exception
    ENDTRY.

    GET TIME STAMP FIELD DATA(systime).
    CONVERT TIME STAMP systime TIME ZONE time_zone INTO DATE DATA(sysdate_local)
                                                        TIME DATA(systime_local).
    TRY.
        DATA(lv_user_bp) = cl_abap_context_info=>get_user_business_partner_id( ).
      CATCH cx_abap_context_info_error.
        ""handle exception
    ENDTRY.

    SELECT SINGLE * FROM zauth_admin_tab
    WHERE userid = @lv_user_bp
    INTO @DATA(ls_auth).

    READ ENTITIES OF zyssi_i_bundle IN LOCAL MODE
       ENTITY bundle ALL FIELDS WITH
      CORRESPONDING #( keys ) RESULT DATA(it_bundle).

    LOOP AT it_bundle ASSIGNING FIELD-SYMBOL(<fs_bundle>).
      IF <fs_bundle>-patientcode IS NOT INITIAL.
        SELECT SINGLE patient_id,
                      full_name,
                      zage,
                      zgender
                 FROM zipd_adm WHERE
                      adm_id = @<fs_bundle>-patientcode
                      INTO @DATA(ls_bundle).


        MODIFY ENTITIES OF zyssi_i_bundle IN LOCAL MODE
        ENTITY bundle UPDATE FIELDS ( PatientId patientname age sex zdate ztime signature )
        WITH VALUE #( ( %key        = <fs_bundle>-%key
                        %is_draft   = <fs_bundle>-%is_draft
                        patientname = ls_bundle-full_name
                        patientid   = ls_bundle-patient_id
                        age         = ls_bundle-zage
                        sex         = ls_bundle-zgender
                        zdate       = sysdate_local
                        ztime       = systime_local
                        signature   = ls_auth-username
                        %control = VALUE #(
                           patientname  = if_abap_behv=>mk-on
                           age          = if_abap_behv=>mk-on
                           sex          = if_abap_behv=>mk-on
                           patientid    = if_abap_behv=>mk-on
                           zdate        = if_abap_behv=>mk-on
                           ztime        = if_abap_behv=>mk-on
                           signature    = if_abap_behv=>mk-on ) ) ) .

      ENDIF.
    ENDLOOP.
  ENDMETHOD.

  METHOD print_form.

    TYPES: BEGIN OF st_xml,
             p_name         TYPE zpatient_name,
             uhid_no        TYPE zpatient_id,
             p_age          TYPE zage,
             sex            TYPE zgender,
             con_name       TYPE zde_char50,
             time           TYPE ztime,
             date           TYPE zdate,
             surgeryname    TYPE zde_char50,
             surgerydate    TYPE zdate,
             bsyes          TYPE zde_yesno,
             bsno           TYPE zde_yesno,
             bssign         TYPE zde_char50,
             bathingyes     TYPE zde_yesno,
             bathingno      TYPE zde_yesno,
             bathingsign    TYPE zde_char50,
             hraremark      TYPE zde_hairmark,
             hrayes         TYPE zde_yesno,
             hrano          TYPE zde_yesno,
             hrasign        TYPE zde_char50,
             surgical60yes  TYPE zde_yesno,
             surgical60no   TYPE zde_yesno,
             surgical60sign TYPE zde_char50,
             scrubyes       TYPE zde_yesno,
             scrubno        TYPE zde_yesno,
             scrubsign      TYPE zde_char50,
             surinsyes      TYPE zde_yesno,
             surinsno       TYPE zde_yesno,
             surinsign      TYPE zde_char50,
             surfaceyes     TYPE zde_yesno,
             surfaceno      TYPE zde_yesno,
             surfacesign    TYPE zde_char50,
             siteskinyes    TYPE zde_yesno,
             siteskinno     TYPE zde_yesno,
             siteskinsign   TYPE zde_char50,
             handscrubyes   TYPE zde_yesno,
             handscrubno    TYPE zde_yesno,
             handscrubsign  TYPE zde_char50,
             oxyyes         TYPE zde_yesno,
             oxyno          TYPE zde_yesno,
             oxysign        TYPE zde_char50,
             normoyes       TYPE zde_yesno,
             normono        TYPE zde_yesno,
             normosign      TYPE zde_char50,
             bglucoyes      TYPE zde_yesno,
             bglucono       TYPE zde_yesno,
             bglucosign     TYPE zde_char50,
             noryes         TYPE zde_yesno,
             norno          TYPE zde_yesno,
             norsign        TYPE zde_char50,
             md0            TYPE i,
             md1            TYPE i,
             md2            TYPE i,
             md3            TYPE i,
             md4            TYPE i,
             md5            TYPE i,
             md6            TYPE i,
             hd0            TYPE i,
             hd1            TYPE i,
             hd2            TYPE i,
             hd3            TYPE i,
             hd4            TYPE i,
             hd5            TYPE i,
             hd6            TYPE i,
             md7            TYPE i,
             md8            TYPE i,
             md9            TYPE i,
             md10           TYPE i,
             md11           TYPE i,
             md12           TYPE i,
             md13           TYPE i,
             hd7            TYPE i,
             hd8            TYPE i,
             hd9            TYPE i,
             hd10           TYPE i,
             hd11           TYPE i,
             hd12           TYPE i,
             hd13           TYPE i,
             md14           TYPE i,
             md15           TYPE i,
             md16           TYPE i,
             md17           TYPE i,
             md18           TYPE i,
             md19           TYPE i,
             md20           TYPE i,
             hd14           TYPE i,
             hd15           TYPE i,
             hd16           TYPE i,
             hd17           TYPE i,
             hd18           TYPE i,
             hd19           TYPE i,
             hd20           TYPE i,
             md21           TYPE i,
             md22           TYPE i,
             md23           TYPE i,
             md24           TYPE i,
             md25           TYPE i,
             md26           TYPE i,
             md27           TYPE i,
             hd21           TYPE i,
             hd22           TYPE i,
             hd23           TYPE i,
             hd24           TYPE i,
             hd25           TYPE i,
             hd26           TYPE i,
             hd27           TYPE i,
             md28           TYPE i,
             md29           TYPE i,
             md30           TYPE i,
             hd28           TYPE i,
             hd29           TYPE i,
             hd30           TYPE i,
             staffsign      TYPE zde_char50,
             staffdate      TYPE zdate,
             STAFFtime      TYPE ztime,
           END OF st_xml,

           BEGIN OF ty_form_body,
             form_name   TYPE c LENGTH 30,
             description TYPE c LENGTH 280,
             note        TYPE c LENGTH 30,
           END OF ty_form_body,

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
           END OF ty_template_body.

    DATA: lt_xml  TYPE STANDARD TABLE OF st_xml,
          wa_xml  TYPE st_xml.

    DATA: rs_form            TYPE ty_form_body,
          rs_template        TYPE ty_template_body,
          http_header_fields TYPE if_web_http_request=>name_value_pairs.

    TRY.
        DATA(time_zone) = cl_abap_context_info=>get_user_time_zone( ).
      CATCH cx_abap_context_info_error.
        "handle exception
    ENDTRY.

    TRY.
        DATA(lv_user_bp) = cl_abap_context_info=>get_user_business_partner_id( ).
      CATCH cx_abap_context_info_error.
        ""handle exception
    ENDTRY.

    SELECT SINGLE * FROM zauth_admin_tab
    WHERE userid = @lv_user_bp
    INTO @DATA(ls_auth).

    READ ENTITIES OF zyssi_i_bundle IN LOCAL MODE
    ENTITY bundle ALL FIELDS WITH
    CORRESPONDING #( keys ) RESULT DATA(it_bundle).

    LOOP AT it_bundle ASSIGNING FIELD-SYMBOL(<fs_bundle>).

      "fill patient info (header)
      wa_xml-p_name               = <fs_bundle>-patientname.
      wa_xml-uhid_no              = <fs_bundle>-patientid.
      wa_xml-p_age                = <fs_bundle>-age.
      wa_xml-sex                  = <fs_bundle>-sex.
      wa_xml-con_name             = <fs_bundle>-surgeon.
      wa_xml-time                 = <fs_bundle>-ztime.
      wa_xml-date                 = <fs_bundle>-zdate.
      wa_xml-surgeryname          = <fs_bundle>-surnm.
      wa_xml-surgerydate          = <fs_bundle>-surdate.
      wa_xml-staffsign            = <fs_bundle>-signatureduty.
      wa_xml-staffdate            = <fs_bundle>-zdate.
      wa_xml-STAFFtime            = <fs_bundle>-ztime.
      wa_xml-hraremark   = <fs_bundle>-hairremark.

      wa_xml-bsyes = COND #( WHEN <fs_bundle>-preblood EQ 'YES' THEN 1 ).
      wa_xml-bsno  = COND #( WHEN <fs_bundle>-preblood EQ 'NO' THEN 1 ).
      IF wa_xml-bsyes IS NOT INITIAL.
        <fs_bundle>-signature = ls_auth-username.
        wa_xml-bssign         = ls_auth-username.
      ELSEIF wa_xml-bsno IS NOT INITIAL.
        <fs_bundle>-signature = ls_auth-username.
        wa_xml-bssign         = ls_auth-username.
      ENDIF.

      wa_xml-bathingyes  = COND #( WHEN <fs_bundle>-preoper EQ 'YES' THEN 1 ).
      wa_xml-bathingno   = COND #( WHEN <fs_bundle>-preoper EQ 'NO' THEN 1 ).
      IF wa_xml-bathingyes IS NOT INITIAL.
        <fs_bundle>-signature = ls_auth-username.
        wa_xml-bathingsign = ls_auth-username.
      ELSEIF wa_xml-bathingno IS NOT INITIAL.
        <fs_bundle>-signature = ls_auth-username.
        wa_xml-bathingsign = ls_auth-username.
      ENDIF.

      wa_xml-hrayes       = COND #( WHEN <fs_bundle>-hair EQ 'YES' THEN 1 ).
      wa_xml-hrano       = COND #( WHEN <fs_bundle>-hair EQ 'NO' THEN 1 ).
      IF wa_xml-hrayes IS NOT INITIAL.
        <fs_bundle>-signature = ls_auth-username.
        wa_xml-hrasign = ls_auth-username.
      ELSEIF wa_xml-hrano IS NOT INITIAL.
        <fs_bundle>-signature = ls_auth-username.
        wa_xml-hrasign = ls_auth-username.
      ENDIF.

      wa_xml-surgical60yes = COND #( WHEN <fs_bundle>-surgicalant EQ 'YES' THEN 1 ).
      wa_xml-surgical60no  = COND #( WHEN <fs_bundle>-surgicalant EQ 'NO' THEN 1 ).
      IF wa_xml-surgical60yes IS NOT INITIAL.
        <fs_bundle>-signature = ls_auth-username.
        wa_xml-surgical60sign = ls_auth-username.
      ELSEIF wa_xml-surgical60no IS NOT INITIAL.
        <fs_bundle>-signature = ls_auth-username.
        wa_xml-surgical60sign = ls_auth-username.
      ENDIF.

      wa_xml-scrubyes     = COND #( WHEN <fs_bundle>-scrub EQ 'YES' THEN 1 ).
      wa_xml-scrubno      = COND #( WHEN <fs_bundle>-scrub EQ 'NO' THEN 1 ).
      IF wa_xml-scrubyes IS NOT INITIAL.
        <fs_bundle>-signature = ls_auth-username.
        wa_xml-scrubsign = ls_auth-username.
      ELSEIF wa_xml-scrubno IS NOT INITIAL.
        <fs_bundle>-signature = ls_auth-username.
        wa_xml-scrubsign = ls_auth-username.
      ENDIF.

      wa_xml-surinsyes    = COND #( WHEN <fs_bundle>-surgicalins EQ 'YES' THEN 1 ).
      wa_xml-surinsno      = COND #( WHEN <fs_bundle>-surgicalins EQ 'NO' THEN 1 ).
      IF wa_xml-surinsyes IS NOT INITIAL.
        <fs_bundle>-signature = ls_auth-username.
        wa_xml-surinsign = ls_auth-username.
      ELSEIF wa_xml-surinsno IS NOT INITIAL.
        <fs_bundle>-signature = ls_auth-username.
        wa_xml-surinsign = ls_auth-username.
      ENDIF.

      wa_xml-surfaceyes = COND #( WHEN <fs_bundle>-surface EQ 'YES' THEN 1 ).
      wa_xml-surfaceno     = COND #( WHEN <fs_bundle>-surface EQ 'NO' THEN 1 ).
      IF wa_xml-surfaceyes IS NOT INITIAL.
        <fs_bundle>-signature = ls_auth-username.
        wa_xml-surfacesign = ls_auth-username.
      ELSEIF wa_xml-surfaceno IS NOT INITIAL.
        <fs_bundle>-signature = ls_auth-username.
        wa_xml-surfacesign = ls_auth-username.
      ENDIF.

      wa_xml-siteskinyes   = COND #( WHEN <fs_bundle>-surgicalsite EQ 'YES' THEN 1 ).
      wa_xml-siteskinno    = COND #( WHEN <fs_bundle>-surgicalsite EQ 'NO' THEN 1 ).
      IF wa_xml-siteskinyes IS NOT INITIAL.
        <fs_bundle>-signature = ls_auth-username.
        wa_xml-siteskinsign = ls_auth-username.
      ELSEIF wa_xml-siteskinno IS NOT INITIAL.
        <fs_bundle>-signature = ls_auth-username.
        wa_xml-siteskinsign = ls_auth-username.
      ENDIF.

      wa_xml-handscrubyes  = COND #( WHEN <fs_bundle>-handscrub EQ 'YES' THEN 1 ).
      wa_xml-handscrubno   = COND #( WHEN <fs_bundle>-handscrub EQ 'NO' THEN 1 ).
      IF wa_xml-handscrubyes IS NOT INITIAL.
        <fs_bundle>-signature = ls_auth-username.
        wa_xml-handscrubsign = ls_auth-username.
      ELSEIF wa_xml-handscrubno IS NOT INITIAL.
        <fs_bundle>-signature = ls_auth-username.
        wa_xml-handscrubsign = ls_auth-username.
      ENDIF.

      wa_xml-oxyyes        = COND #( WHEN <fs_bundle>-oxygen EQ 'YES' THEN 1 ).
      wa_xml-oxyno         = COND #( WHEN <fs_bundle>-oxygen EQ 'NO' THEN 1 ).
      IF wa_xml-oxyyes IS NOT INITIAL.
        <fs_bundle>-signature = ls_auth-username.
        wa_xml-oxysign = ls_auth-username.
      ELSEIF wa_xml-oxyno IS NOT INITIAL.
        <fs_bundle>-signature = ls_auth-username.
        wa_xml-oxysign = ls_auth-username.
      ENDIF.

      wa_xml-normoyes    = COND #( WHEN <fs_bundle>-normoth EQ 'YES' THEN 1 ).
      wa_xml-normono       = COND #( WHEN <fs_bundle>-normoth EQ 'NO' THEN 1 ).
      IF wa_xml-normoyes IS NOT INITIAL.
        <fs_bundle>-signature = ls_auth-username.
        wa_xml-normosign = ls_auth-username.
      ELSEIF wa_xml-normono IS NOT INITIAL.
        <fs_bundle>-signature = ls_auth-username.
        wa_xml-normosign = ls_auth-username.
      ENDIF.

      wa_xml-bglucoyes   = COND #( WHEN <fs_bundle>-bloodglucose EQ 'YES' THEN 1 ).
      wa_xml-bglucono      = COND #( WHEN <fs_bundle>-bloodglucose EQ 'NO' THEN 1 ).
      IF wa_xml-bglucoyes IS NOT INITIAL.
        <fs_bundle>-signature = ls_auth-username.
        wa_xml-bglucosign = ls_auth-username.
      ELSEIF wa_xml-bglucono IS NOT INITIAL.
        <fs_bundle>-signature = ls_auth-username.
        wa_xml-bglucosign = ls_auth-username.
      ENDIF.

      wa_xml-noryes       = COND #( WHEN <fs_bundle>-normovo EQ 'YES' THEN 1 ).
      wa_xml-norno  = COND #( WHEN <fs_bundle>-normovo EQ 'NO' THEN 1 ).
      IF wa_xml-noryes IS NOT INITIAL.
        <fs_bundle>-signature = ls_auth-username.
        wa_xml-norsign = ls_auth-username.
      ELSEIF wa_xml-norno IS NOT INITIAL.
        <fs_bundle>-signature = ls_auth-username.
        wa_xml-norsign = ls_auth-username.
      ENDIF.

        wa_xml-md0  = COND #( WHEN <fs_bundle>-md0 EQ 'YES' THEN 1 ELSE 0 ).
        wa_xml-md1  = COND #( WHEN <fs_bundle>-md1 EQ 'YES' THEN 1 ELSE 0 ).
        wa_xml-md2  = COND #( WHEN <fs_bundle>-md2 EQ 'YES' THEN 1 ELSE 0 ).
        wa_xml-md3  = COND #( WHEN <fs_bundle>-md3 EQ 'YES' THEN 1 ELSE 0 ).
        wa_xml-md4  = COND #( WHEN <fs_bundle>-md4 EQ 'YES' THEN 1 ELSE 0 ).
        wa_xml-md5  = COND #( WHEN <fs_bundle>-md5 EQ 'YES' THEN 1 ELSE 0 ).
        wa_xml-md6  = COND #( WHEN <fs_bundle>-md6 EQ 'YES' THEN 1 ELSE 0 ).
        wa_xml-md7  = COND #( WHEN <fs_bundle>-md7 EQ 'YES' THEN 1 ELSE 0 ).
        wa_xml-md8  = COND #( WHEN <fs_bundle>-md8 EQ 'YES' THEN 1 ELSE 0 ).
        wa_xml-md9  = COND #( WHEN <fs_bundle>-md9 EQ 'YES' THEN 1 ELSE 0 ).
        wa_xml-md10 = COND #( WHEN <fs_bundle>-md10 EQ 'YES' THEN 1 ELSE 0 ).
        wa_xml-md11 = COND #( WHEN <fs_bundle>-md11 EQ 'YES' THEN 1 ELSE 0 ).
        wa_xml-md12 = COND #( WHEN <fs_bundle>-md12 EQ 'YES' THEN 1 ELSE 0 ).
        wa_xml-md13 = COND #( WHEN <fs_bundle>-md13 EQ 'YES' THEN 1 ELSE 0 ).
        wa_xml-md14 = COND #( WHEN <fs_bundle>-md14 EQ 'YES' THEN 1 ELSE 0 ).
        wa_xml-md15 = COND #( WHEN <fs_bundle>-md15 EQ 'YES' THEN 1 ELSE 0 ).
        wa_xml-md16 = COND #( WHEN <fs_bundle>-md16 EQ 'YES' THEN 1 ELSE 0 ).
        wa_xml-md17 = COND #( WHEN <fs_bundle>-md17 EQ 'YES' THEN 1 ELSE 0 ).
        wa_xml-md18 = COND #( WHEN <fs_bundle>-md18 EQ 'YES' THEN 1 ELSE 0 ).
        wa_xml-md19 = COND #( WHEN <fs_bundle>-md19 EQ 'YES' THEN 1 ELSE 0 ).
        wa_xml-md20 = COND #( WHEN <fs_bundle>-md20 EQ 'YES' THEN 1 ELSE 0 ).
        wa_xml-md21 = COND #( WHEN <fs_bundle>-md21 EQ 'YES' THEN 1 ELSE 0 ).
        wa_xml-md22 = COND #( WHEN <fs_bundle>-md22 EQ 'YES' THEN 1 ELSE 0 ).
        wa_xml-md23 = COND #( WHEN <fs_bundle>-md23 EQ 'YES' THEN 1 ELSE 0 ).
        wa_xml-md24 = COND #( WHEN <fs_bundle>-md24 EQ 'YES' THEN 1 ELSE 0 ).
        wa_xml-md25 = COND #( WHEN <fs_bundle>-md25 EQ 'YES' THEN 1 ELSE 0 ).
        wa_xml-md26 = COND #( WHEN <fs_bundle>-md26 EQ 'YES' THEN 1 ELSE 0 ).
        wa_xml-md27 = COND #( WHEN <fs_bundle>-md27 EQ 'YES' THEN 1 ELSE 0 ).
        wa_xml-md28 = COND #( WHEN <fs_bundle>-md28 EQ 'YES' THEN 1 ELSE 0 ).
        wa_xml-md29 = COND #( WHEN <fs_bundle>-md29 EQ 'YES' THEN 1 ELSE 0 ).
        wa_xml-md30 = COND #( WHEN <fs_bundle>-md30 EQ 'YES' THEN 1 ELSE 0 ).

        wa_xml-hd0  = COND #( WHEN <fs_bundle>-handd0 EQ 'YES' THEN 1 ELSE 0 ).
        wa_xml-hd1  = COND #( WHEN <fs_bundle>-handd1 EQ 'YES' THEN 1 ELSE 0 ).
        wa_xml-hd2  = COND #( WHEN <fs_bundle>-handd2 EQ 'YES' THEN 1 ELSE 0 ).
        wa_xml-hd3  = COND #( WHEN <fs_bundle>-handd3 EQ 'YES' THEN 1 ELSE 0 ).
        wa_xml-hd4  = COND #( WHEN <fs_bundle>-handd4 EQ 'YES' THEN 1 ELSE 0 ).
        wa_xml-hd5  = COND #( WHEN <fs_bundle>-handd5 EQ 'YES' THEN 1 ELSE 0 ).
        wa_xml-hd6  = COND #( WHEN <fs_bundle>-handd6 EQ 'YES' THEN 1 ELSE 0 ).
        wa_xml-hd7  = COND #( WHEN <fs_bundle>-handd7 EQ 'YES' THEN 1 ELSE 0 ).
        wa_xml-hd8  = COND #( WHEN <fs_bundle>-handd8 EQ 'YES' THEN 1 ELSE 0 ).
        wa_xml-hd9  = COND #( WHEN <fs_bundle>-handd9 EQ 'YES' THEN 1 ELSE 0 ).
        wa_xml-hd10 = COND #( WHEN <fs_bundle>-handd10 EQ 'YES' THEN 1 ELSE 0 ).
        wa_xml-hd11 = COND #( WHEN <fs_bundle>-handd11 EQ 'YES' THEN 1 ELSE 0 ).
        wa_xml-hd12 = COND #( WHEN <fs_bundle>-handd12 EQ 'YES' THEN 1 ELSE 0 ).
        wa_xml-hd13 = COND #( WHEN <fs_bundle>-handd13 EQ 'YES' THEN 1 ELSE 0 ).
        wa_xml-hd14 = COND #( WHEN <fs_bundle>-handd14 EQ 'YES' THEN 1 ELSE 0 ).
        wa_xml-hd15 = COND #( WHEN <fs_bundle>-handd15 EQ 'YES' THEN 1 ELSE 0 ).
        wa_xml-hd16 = COND #( WHEN <fs_bundle>-handd16 EQ 'YES' THEN 1 ELSE 0 ).
        wa_xml-hd17 = COND #( WHEN <fs_bundle>-handd17 EQ 'YES' THEN 1 ELSE 0 ).
        wa_xml-hd18 = COND #( WHEN <fs_bundle>-handd18 EQ 'YES' THEN 1 ELSE 0 ).
        wa_xml-hd19 = COND #( WHEN <fs_bundle>-handd19 EQ 'YES' THEN 1 ELSE 0 ).
        wa_xml-hd20 = COND #( WHEN <fs_bundle>-handd20 EQ 'YES' THEN 1 ELSE 0 ).
        wa_xml-hd21 = COND #( WHEN <fs_bundle>-handd21 EQ 'YES' THEN 1 ELSE 0 ).
        wa_xml-hd22 = COND #( WHEN <fs_bundle>-handd22 EQ 'YES' THEN 1 ELSE 0 ).
        wa_xml-hd23 = COND #( WHEN <fs_bundle>-handd23 EQ 'YES' THEN 1 ELSE 0 ).
        wa_xml-hd24 = COND #( WHEN <fs_bundle>-handd24 EQ 'YES' THEN 1 ELSE 0 ).
        wa_xml-hd25 = COND #( WHEN <fs_bundle>-handd25 EQ 'YES' THEN 1 ELSE 0 ).
        wa_xml-hd26 = COND #( WHEN <fs_bundle>-handd26 EQ 'YES' THEN 1 ELSE 0 ).
        wa_xml-hd27 = COND #( WHEN <fs_bundle>-handd27 EQ 'YES' THEN 1 ELSE 0 ).
        wa_xml-hd28 = COND #( WHEN <fs_bundle>-handd28 EQ 'YES' THEN 1 ELSE 0 ).
        wa_xml-hd29 = COND #( WHEN <fs_bundle>-handd29 EQ 'YES' THEN 1 ELSE 0 ).
        wa_xml-hd30 = COND #( WHEN <fs_bundle>-handd30 EQ 'YES' THEN 1 ELSE 0 ).

      DATA(lo_xml_conv2) = cl_sxml_string_writer=>create( type = if_sxml=>co_xt_xml10 ).
      CALL TRANSFORMATION ztrans_ssi_bundle SOURCE root = wa_xml  RESULT XML lo_xml_conv2.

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

      TRY.
          "create http destination by url; API endpoint for API sandbox
          DATA(lo_http_destination2_pres) =
            cl_http_destination_provider=>create_by_url( 'https://adsrestapi-formsprocessing.cfapps.us10.hana.ondemand.com/v1/forms/ZYEMR_SSI_BUNDLE' ).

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
          "create http destination by url; API endpoint for API sandbox
          DATA(lo_http_destination3_pres) =
            cl_http_destination_provider=>create_by_url( 'https://adsrestapi-formsprocessing.cfapps.us10.hana.ondemand.com/v1/forms/ZYEMR_SSI_BUNDLE/templates/ZYEMR_SSI_BUNDLE' ).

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
*              lo_web_http_request3_pres->set_text( '{"changeNotAllowed":false,"embedFont":0,"formLocale":"en_US","printQueue":"PRINT_QUEUE","formType":"print","printNotAllowed":false,"taggedPdf":1,"xdpTemplate":"ZDAILY_INTAKE_OUTPUT"}' ).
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

      <fs_bundle>-attachment = lv_pdf.
      <fs_bundle>-mimetype = 'APPLICATION/PDF'.

      CONCATENATE 'SSI Bundle Checklist_' <fs_bundle>-patientcode  INTO <fs_bundle>-filename.

      MODIFY ENTITIES OF zyssi_i_bundle IN LOCAL MODE
      ENTITY bundle
      UPDATE FIELDS (  attachment mimetype filename )
      WITH CORRESPONDING #( it_bundle )
      REPORTED DATA(report_pdf)
      FAILED DATA(failed_pdf).

*    "Read changed data for action result
      READ ENTITIES OF zyssi_i_bundle IN LOCAL MODE
      ENTITY bundle
      ALL FIELDS WITH
      CORRESPONDING #( keys )
      RESULT DATA(dis).

      result = VALUE #( FOR diss IN dis
               ( %tky   = diss-%tky
                 %param = diss ) ).

    ENDLOOP. "loop over it_patient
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
