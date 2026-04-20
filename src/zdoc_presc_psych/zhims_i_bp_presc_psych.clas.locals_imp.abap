CLASS lhc_zhims_i_presc_psych_med DEFINITION INHERITING FROM cl_abap_behavior_handler.

  PRIVATE SECTION.

    METHODS get_instance_features FOR INSTANCE FEATURES
      IMPORTING keys REQUEST requested_features FOR zhims_i_presc_psych_med RESULT result.

ENDCLASS.

CLASS lhc_zhims_i_presc_psych_med IMPLEMENTATION.

  METHOD get_instance_features.
*  TRY.
*        DATA(lv_user_bp) = cl_abap_context_info=>get_user_business_partner_id( ).
*      CATCH cx_abap_context_info_error.
*
*    ENDTRY.
*  SELECT SINGLE * FROM zauth_admin_tab
*    WHERE appname = 'PSYCH_MED'
*    AND userid = @lv_user_bp
*    INTO @DATA(ls_auth_med).

  ENDMETHOD.

ENDCLASS.

CLASS lhc_zhims_i_presc_psych DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.
    METHODS:
      get_global_authorizations FOR GLOBAL AUTHORIZATION
        IMPORTING
        REQUEST requested_authorizations FOR zhimsiprescpsych
        RESULT result,
      get_instance_features FOR INSTANCE FEATURES
        IMPORTING keys REQUEST requested_features FOR zhimsiprescpsych RESULT result.

    METHODS print FOR MODIFY
      IMPORTING keys FOR ACTION zhimsiprescpsych~print.

    METHODS setpredefined_data FOR DETERMINE ON MODIFY
      IMPORTING keys FOR zhimsiprescpsych~setpredefined_data.

    METHODS system_datetime FOR DETERMINE ON SAVE
      IMPORTING keys FOR zhimsiprescpsych~system_datetime.
    METHODS get_instance_authorizations FOR INSTANCE AUTHORIZATION
      IMPORTING keys REQUEST requested_authorizations FOR zhimsiprescpsych RESULT result.
    METHODS fetchpreviousdata FOR DETERMINE ON MODIFY
      IMPORTING keys FOR zhimsiprescpsych~fetchpreviousdata.
    METHODS earlynumbering_cba_med FOR NUMBERING
      IMPORTING entities FOR CREATE zhimsiprescpsych\_med.
    DATA:
      mo_http_destination TYPE REF TO if_http_destination,
      mv_client           TYPE REF TO if_web_http_client.
    DATA:
    mv_use_dest_srv TYPE abap_boolean.
    METHODS:
      __close_request,
      __conv_path
        IMPORTING
                  iv_path        TYPE string
        RETURNING VALUE(rv_path) TYPE string,
      __get_request
        RETURNING VALUE(ro_request) TYPE REF TO if_web_http_request,
      __json2abap
        IMPORTING
          ir_input_data TYPE data
        CHANGING
          cr_abap_data  TYPE data,
      __execute
        IMPORTING
                  i_method           TYPE if_web_http_client=>method
        RETURNING VALUE(ro_response) TYPE REF TO if_web_http_response,
      map_messages
        IMPORTING
          opd_bill TYPE zadm_id
          messages TYPE any
        CHANGING
          failed   TYPE any
          reported TYPE any.

ENDCLASS.

CLASS lhc_zhims_i_presc_psych IMPLEMENTATION.
  METHOD __close_request.

  ENDMETHOD.
  METHOD map_messages.

  ENDMETHOD.
  METHOD __conv_path.

  ENDMETHOD.

  METHOD __get_request.
    ro_request = mv_client->get_http_request( ).
    ro_request->set_header_fields( VALUE #(
      ( name = 'Accept' value = 'application/json, text/plain, */*'  )
      ( name = 'Content-Type' value = 'application/json;charset=utf-8'  )
    ) ).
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

  METHOD __execute.
    TRY.
        ro_response = mv_client->execute( i_method = i_method ).
        DATA(response_body) = ro_response->get_text( ).
        DATA(response_headers) = ro_response->get_header_fields( ).
      CATCH cx_web_message_error.

      CATCH cx_web_http_client_error INTO DATA(lo_http_error).

    ENDTRY.
  ENDMETHOD.


  METHOD get_global_authorizations.
    TRY.
        DATA(lv_user_bp) = cl_abap_context_info=>get_user_business_partner_id( ).
      CATCH cx_abap_context_info_error.

    ENDTRY.
    SELECT SINGLE * FROM zauth_admin_tab
    WHERE appname = 'PSYCH'
    AND userid = @lv_user_bp
    INTO @DATA(ls_auth).

    IF requested_authorizations-%create = if_abap_behv=>mk-on.
      IF ls_auth-createflag = abap_true.
        result-%create =  if_abap_behv=>auth-allowed.
      ELSE.
        result-%create =  if_abap_behv=>auth-unauthorized .
      ENDIF.
    ENDIF.
    IF requested_authorizations-%action-print = if_abap_behv=>mk-on.
      IF ls_auth-readflag = abap_true.
        result-%action-print =  if_abap_behv=>auth-allowed.
      ELSE.
        result-%action-print =  if_abap_behv=>auth-unauthorized .
      ENDIF.
    ENDIF."
  ENDMETHOD.
  METHOD get_instance_features.

    READ ENTITIES OF zhims_i_presc_psych IN LOCAL MODE
   ENTITY zhimsiprescpsych
   ALL  FIELDS
   WITH CORRESPONDING #( keys )
   RESULT DATA(lt_cardiology).

    TRY.
        DATA(lv_user_bp) = cl_abap_context_info=>get_user_business_partner_id( ).
      CATCH cx_abap_context_info_error.
        "handle exception
    ENDTRY.
    SELECT SINGLE * FROM zauth_admin_tab
    WHERE appname = 'PSYCH'
    AND userid = @lv_user_bp
    INTO @DATA(ls_auth).
*  SELECT SINGLE * FROM zauth_admin_tab
*    WHERE appname = 'PSYCH_MED'
*    AND userid = @lv_user_bp
*    INTO @DATA(ls_auth_med).
    LOOP AT lt_cardiology ASSIGNING FIELD-SYMBOL(<fs_cardiology>).
      SELECT SINGLE * FROM zpresc_psych
      WHERE zuid = @<fs_cardiology>-zuid
      AND opd_bill = @<fs_cardiology>-opdbill
      INTO @DATA(psych_db) .
      APPEND VALUE #( %tky = <fs_cardiology>-%tky
      %field-painscore = COND #( WHEN <fs_cardiology>-painscrn = 'YES'
                                        THEN if_abap_behv=>fc-f-mandatory
                                        ELSE if_abap_behv=>fc-f-read_only )
            %field-painmanage = COND #( WHEN <fs_cardiology>-painscrn = 'YES'
                                        THEN if_abap_behv=>fc-f-mandatory
                                        ELSE if_abap_behv=>fc-f-read_only )
            %field-infromoth = COND #( WHEN <fs_cardiology>-infromant = 'OTHER'
                                        THEN if_abap_behv=>fc-f-mandatory
                                        ELSE if_abap_behv=>fc-f-read_only )
            %field-hosstay = COND #( WHEN <fs_cardiology>-hosrequir = 'YES'
                                        THEN if_abap_behv=>fc-f-mandatory
                                        ELSE if_abap_behv=>fc-f-read_only )
            %update = COND #( WHEN ls_auth-updateflag = abap_true OR psych_db IS INITIAL
                                       THEN if_abap_behv=>fc-o-enabled
                                       ELSE if_abap_behv=>fc-o-disabled )
            %action-edit = COND #( WHEN ls_auth-updateflag = abap_true OR psych_db IS INITIAL
                                       THEN if_abap_behv=>fc-o-enabled
                                       ELSE if_abap_behv=>fc-o-disabled )
           %delete = COND #( WHEN ls_auth-deleteflag = abap_true
                                       THEN if_abap_behv=>fc-o-enabled
                                       ELSE if_abap_behv=>fc-o-disabled )
           %action-print = COND #( WHEN ls_auth-readflag = abap_true
                                   AND <fs_cardiology>-%is_draft = if_abap_behv=>mk-off
                                       THEN if_abap_behv=>fc-o-enabled
                                       ELSE if_abap_behv=>fc-o-disabled )
*           %assoc-_med =   COND #(     WHEN  ls_auth_med-createflag = abap_true
*                                       THEN if_abap_behv=>fc-o-enabled
*                                       ELSE if_abap_behv=>fc-o-disabled )
                                               ) TO result.
    ENDLOOP.

  ENDMETHOD.

  METHOD print.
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
    DATA: wa_meditem TYPE ty_med_item,
          it_meditem TYPE TABLE OF ty_med_item.
    DATA: wa_medhead TYPE ty_med_head,
          it_medhead TYPE TABLE OF ty_med_head.
    DATA: wa_note TYPE ty_note,
          it_note TYPE TABLE OF ty_note.
    TYPES: BEGIN OF root,
             opd_bill      TYPE zadm_id,
             patname       TYPE string,
             doc_name      TYPE zdoctorname,
             bill_date     TYPE zdate,
             pat_age       TYPE c LENGTH 50,
             uhid          TYPE zadm_id,
             gender        TYPE zgender,
             vist_date     TYPE zdate,
             payername     TYPE c LENGTH 120,
             nopain        TYPE c LENGTH 1,
             pain          TYPE c LENGTH 1,
             pain_score    TYPE zpain_score,
             pmd_no        TYPE c LENGTH 1,
             pmd_yes       TYPE c LENGTH 1,
             past_medi     TYPE string,
             family_hist   TYPE string,
             social_hist   TYPE string,
             informant     TYPE string,
             chiefvalue    TYPE string,
             present_val   TYPE string,
             allergy       TYPE string,
             occup         TYPE string,
             marital_st    TYPE string,
             education     TYPE string,
             accomp        TYPE string,
             religion      TYPE string,
             prime_lan     TYPE string,
             personal_hist TYPE string,
             current_medi  TYPE string,
             speech        TYPE string,
             mood_affect   TYPE string,
             thought       TYPE string,
             association   TYPE string,
             abno_tho      TYPE string,
             memory        TYPE string,
             orient        TYPE string,
             atten_concern TYPE string,
             langua        TYPE string,
             knowl         TYPE string,
             judge         TYPE string,
             bp            TYPE zphy_sbp,
             temp          TYPE zphy_sbp,
             resp          TYPE zphy_sbp,
             height        TYPE zphy_sbp,
             weight        TYPE zphy_sbp,
             pulse         TYPE zphy_sbp,
             regularity    TYPE zphy_sbp,
             char          TYPE zphy_sbp,
             genapp        TYPE string,
             hr_yes        TYPE c LENGTH 1,
             hr_no         TYPE c LENGTH 1,
             elos          TYPE  ztreat_extm_len,
             curr_date     TYPE datum,
             curr_time     TYPE uzeit,
             signature     TYPE zattach,
             pdfd          TYPE string,
             med_head      TYPE STANDARD TABLE OF ty_med_head WITH NON-UNIQUE DEFAULT KEY,
             med_item      TYPE STANDARD TABLE OF ty_med_item WITH NON-UNIQUE DEFAULT KEY,
             note          TYPE STANDARD TABLE OF ty_note WITH NON-UNIQUE DEFAULT KEY,
             remarks       TYPE string,
             ifother       TYPE string,
             docname2      TYPE string,
             doc_degree    TYPE string,
             doc_reg       TYPE string,
             follow_date   TYPE string,
             inv_plan      TYPE string,
             medi_adv      TYPE string,
           END OF root.
    DATA : it_xml TYPE STANDARD TABLE OF root,
           wa_xml TYPE root.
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
    READ     ENTITIES OF zhims_i_presc_psych IN LOCAL MODE
                 ENTITY zhimsiprescpsych ALL FIELDS WITH
                 CORRESPONDING #( keys ) RESULT DATA(it_nursing)
             .
    READ ENTITIES OF zhims_i_presc_psych IN LOCAL MODE
    ENTITY zhimsiprescpsych BY \_med
    ALL FIELDS
    WITH CORRESPONDING #( keys )
    RESULT DATA(it_med_pdf).
    LOOP AT it_nursing INTO DATA(wa_nurse).

      SELECT SINGLE * FROM zhims_i_zopd_nursing_station WHERE opdbill = @wa_nurse-opdbill INTO @DATA(ls_nurs_detl).
      SELECT SINGLE * FROM zopd_bill WHERE opd_bill = @wa_nurse-opdbill INTO @DATA(ls_payer).
      SELECT SINGLE * FROM zclinic_book WHERE opd_id = @wa_nurse-opdbill AND doctorid = @wa_nurse-doctorid INTO @DATA(ls_clinic).
      SELECT SINGLE * FROM zpatient_reg
      WHERE customerid EQ @wa_nurse-patientid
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
      wa_xml-opd_bill          = wa_nurse-opdbill.
*      wa_xml-patname           = ls_payer-pat_name.
      wa_xml-doc_name          = ls_clinic-docname.
      wa_xml-bill_date         = ls_payer-zdate.
      wa_xml-uhid              = wa_nurse-patientid.
      wa_xml-gender            = ls_patreg-zgender.
      wa_xml-vist_date         = ls_clinic-book_date.
      wa_xml-occup             = wa_nurse-occupation      .
      wa_xml-marital_st        = wa_nurse-maritalstatus   .
      wa_xml-education         = wa_nurse-education       .
      wa_xml-accomp            = wa_nurse-accompainedby              .
      wa_xml-religion          = wa_nurse-religion  .
      wa_xml-prime_lan         = wa_nurse-primarylanguage   .
      wa_xml-chiefvalue        = wa_nurse-chiefcomp.
      wa_xml-present_val       = wa_nurse-histprstill.
      wa_xml-allergy           = wa_nurse-allergy.

      IF  wa_nurse-infromant IS NOT INITIAL.
        IF  wa_nurse-infromant  = 'OTHER' .
          wa_xml-informant = | Informant: { wa_nurse-infromoth }|.
        ELSE.
          wa_xml-informant =  | Informant: { wa_nurse-infromant }| .
        ENDIF.
      ENDIF.
      wa_xml-present_val   = wa_nurse-histprstill.
      IF wa_nurse-painscrn = 'YES'.
        wa_xml-nopain        = '0'.
        wa_xml-pain          = '1'.

        wa_xml-pain_score    = wa_nurse-painscore.
        IF wa_nurse-painmanage = 'YES'.
          wa_xml-pmd_no      = '0'.
          wa_xml-pmd_yes      = '1'.
        ELSEIF  wa_nurse-painmanage = 'NO'.
          wa_xml-pmd_no      = '1'.
          wa_xml-pmd_yes      = '0'.
        ENDIF.
      ELSEIF wa_nurse-painscrn = 'NO'.
        wa_xml-nopain        = '1'.
        wa_xml-pain          = '0'.
      ENDIF.
      wa_xml-past_medi     = wa_nurse-pastmedhist.
      wa_xml-family_hist   = wa_nurse-familyhist.
      wa_xml-social_hist   = wa_nurse-socialhist.
      wa_xml-personal_hist = wa_nurse-personalhist.
      wa_xml-current_medi  = wa_nurse-currmedi.

      wa_xml-bp                 = wa_nurse-phybp     .
      wa_xml-temp               = wa_nurse-phyresp   .
      wa_xml-resp               = wa_nurse-physpo2   .
      wa_xml-height             = wa_nurse-phyheight .
      wa_xml-weight             = wa_nurse-phyweight .
      wa_xml-pulse              = wa_nurse-phytemp   .
*      wa_xml-regularity         = wa_nurse-.
*      wa_xml-char
      wa_xml-genapp          = wa_nurse-genaralappear.
      wa_xml-speech          = wa_nurse-mexamspeech   .
      wa_xml-mood_affect     = wa_nurse-mexammood     .
      wa_xml-thought         = wa_nurse-mexamthought      .
      wa_xml-association     = wa_nurse-mexamassoc  .
      wa_xml-abno_tho        = wa_nurse-mexamabnormal  .
      wa_xml-memory          = wa_nurse-mexammemory  .
      wa_xml-orient          = wa_nurse-mexamorien     .
      wa_xml-atten_concern   = wa_nurse-mexamconcern   .
      wa_xml-langua          = wa_nurse-mexamlanguage  .
      wa_xml-knowl           = wa_nurse-mexamknowledge .
      wa_xml-judge           = wa_nurse-mexamjudgment  .
      wa_xml-pdfd = wa_nurse-prodiagnosis.

      wa_xml-inv_plan = wa_nurse-treatinves.
      wa_xml-medi_adv = wa_nurse-treatmain.

      IF wa_nurse-hosrequir = 'YES'.
        wa_xml-hr_yes = '1'.
        wa_xml-hr_no = '0'.
        wa_xml-elos = wa_nurse-hosstay.
      ELSEIF wa_nurse-hosrequir = 'NO'.
        wa_xml-hr_yes = '0'.
        wa_xml-hr_no = '1'.
      ENDIF.
      wa_xml-remarks         = wa_nurse-remarks.
      wa_xml-ifother        = wa_nurse-ifother.
      DATA(followdate) = | { wa_nurse-followdate DATE = USER } |.
      wa_xml-follow_date     =  wa_nurse-followdate.
      SELECT SINGLE * FROM zdoctor_sign WHERE doctoruserid = @wa_nurse-zcreatedby INTO @DATA(user).
      SELECT SINGLE * FROM zvh_doctors WHERE doctorid = @user-doctorid
      INTO @DATA(doc_details).
      wa_xml-doc_degree  = doc_details-doctordegree.
      wa_xml-doc_reg  = doc_details-doctorreg.
      wa_xml-docname2 = ls_clinic-docname.
      SELECT SINGLE attachment FROM zdoctor_sign WHERE doctoruserid = @wa_nurse-zcreatedby INTO @wa_xml-signature.
      wa_xml-curr_date = sys_date.
      wa_xml-curr_time = systime_local.
      SORT : it_med_pdf BY slno ASCENDING.
      DATA(note_flag) = 1.
      LOOP AT it_med_pdf ASSIGNING FIELD-SYMBOL(<fs_med_pdf>).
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

      MOVE-CORRESPONDING it_meditem TO wa_xml-med_item.
      MOVE-CORRESPONDING it_medhead TO wa_xml-med_head .
      MOVE-CORRESPONDING it_note TO wa_xml-note.

      DATA(lo_xml_conv2) = cl_sxml_string_writer=>create( type = if_sxml=>co_xt_xml10 ).
      CALL TRANSFORMATION zopd_doc_presc_psych SOURCE root = wa_xml  RESULT XML lo_xml_conv2.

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
                                         THEN 'ZOPD_DOC_PRESC_PSYCH'
                                        WHEN ls_patreg-zloc_detl = 'SILIGURI'
                                         THEN 'ZSL_PSYCHATRIC' ).

      " Dynamically construct the endpoint string (Note the shorter URL path here)
      DATA(lv_endpoint1) = |https://adsrestapi-formsprocessing.cfapps.us10.hana.ondemand.com/v1/forms/{ lv_form_name }|.

* End Changes by Ishani Jana

      TRY.
          "create http destination by url; API endpoint for API sandbox
          DATA(lo_http_destination2_pres) =
          cl_http_destination_provider=>create_by_url( lv_endpoint1 ).           " Added by Ishani Jana
*          cl_http_destination_provider=>create_by_url( 'https://adsrestapi-formsprocessing.cfapps.us10.hana.ondemand.com/v1/forms/ZOPD_DOC_PRESC_PSYCH' ).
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
*          cl_http_destination_provider=>create_by_url( 'https://adsrestapi-formsprocessing.cfapps.us10.hana.ondemand.com/v1/forms/ZOPD_DOC_PRESC_PSYCH/templates/ZOPD_DOC_PRESC_PSYCH' ).
          CLEAR lv_endpoint2.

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

      wa_nurse-attachment = lv_pdf.
      wa_nurse-mimetype = 'APPLICATION/PDF'.

      CONCATENATE 'Prescription' wa_nurse-opdbill  '.PDF' INTO wa_nurse-filename.


      MODIFY it_nursing FROM wa_nurse TRANSPORTING attachment mimetype filename WHERE zuid EQ wa_nurse-zuid.
      MODIFY ENTITIES OF zhims_i_presc_psych IN LOCAL MODE
      ENTITY zhimsiprescpsych
      UPDATE FIELDS ( attachment mimetype filename  )
      WITH CORRESPONDING #( it_nursing )
      REPORTED DATA(report_pdf)
      FAILED DATA(failed_pdf).
    ENDLOOP.

  ENDMETHOD.

  METHOD setpredefined_data.
    READ ENTITIES OF zhims_i_presc_psych IN LOCAL MODE
       ENTITY zhimsiprescpsych ALL FIELDS WITH
       CORRESPONDING #( keys ) RESULT DATA(it_nursing).
    LOOP AT it_nursing INTO DATA(wa_nurse).

      SELECT SINGLE * FROM zvh_opd_bill WHERE opdbill = @wa_nurse-opdbill INTO @DATA(ls_pat_detl).
      SELECT SINGLE * FROM zopd_nurse_presc WHERE opdbill = @wa_nurse-opdbill INTO @DATA(ls_nur_detl).

      MODIFY ENTITIES OF zhims_i_presc_psych IN LOCAL MODE
      ENTITY zhimsiprescpsych
      UPDATE FIELDS ( patientname gender patientid opddate doctorname doctorid age ageunit
                      payername phybp phytemp phyresp phyheight phyweight  )
      WITH VALUE #( ( %key = wa_nurse-%key
                      %is_draft = wa_nurse-%is_draft
                      patientname      = ls_pat_detl-patientname
                      gender           = ls_pat_detl-gender
                      patientid        = ls_pat_detl-patientid
                      opddate          = ls_pat_detl-opddate
                      doctorname       = ls_pat_detl-doctorname
                      doctorid         = ls_pat_detl-doctorid
                      age              = ls_pat_detl-age
                      ageunit         = ls_pat_detl-age_unit
                      payername        = ls_pat_detl-payername
                      phybp           =  ls_nur_detl-bodypres
                      phytemp         =  ls_nur_detl-bodytemp
                      phyresp         =  ls_nur_detl-resprate
                      phyheight       =  ls_nur_detl-height
                      phyweight       =  ls_nur_detl-weight
*                      phy_pulse        =  ls_nur_detl-pulse
*                      phy_rhythm       =  ls_nur_detl-resprate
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
                      phybp           = if_abap_behv=>mk-on
                      phytemp         = if_abap_behv=>mk-on
                      phyresp         = if_abap_behv=>mk-on
                      phyheight       = if_abap_behv=>mk-on
                      phyweight       = if_abap_behv=>mk-on
*                      phypulse        = if_abap_behv=>m7

                       ) ) ).
    ENDLOOP.
  ENDMETHOD.

  METHOD system_datetime.
    TRY.
        DATA(time_zone) = cl_abap_context_info=>get_user_time_zone( ).
      CATCH cx_abap_context_info_error.

    ENDTRY.
    GET TIME STAMP FIELD DATA(systime).

    CONVERT TIME STAMP systime TIME ZONE time_zone INTO TIME DATA(systime_local).
    CONVERT TIME STAMP systime TIME ZONE time_zone INTO DATE DATA(sys_date).
    READ ENTITIES OF zhims_i_presc_psych IN LOCAL MODE
      ENTITY zhimsiprescpsych ALL FIELDS WITH
      CORRESPONDING #( keys ) RESULT DATA(it_nursing).
    MODIFY ENTITIES OF zhims_i_presc_psych IN LOCAL MODE
      ENTITY zhimsiprescpsych
      UPDATE FIELDS ( zdate ztime )
      WITH VALUE #( FOR ls_nurs IN it_nursing (
                                                %key = ls_nurs-%key
                                                %is_draft = ls_nurs-%is_draft
                                                zdate = sys_date
                                                ztime =  systime_local
                                                %control = VALUE #(
                                                zdate = if_abap_behv=>mk-on
                                                ztime =  if_abap_behv=>mk-on
                                                 ) ) ).
  ENDMETHOD.

  METHOD earlynumbering_cba_med.
    SELECT opdbill, slno, zuid FROM zpsych_meddt
     FOR ALL ENTRIES IN @entities
     WHERE opdbill = @entities-opdbill
     AND zuid = @entities-zuid
      INTO TABLE @DATA(lt_tab).
    DATA lv_itemno TYPE zopd_doc_ser-slno.
    DATA(lt_final_keys) = entities.
    DATA lv_d TYPE zopd_doc_ser-slno.
    LOOP AT lt_final_keys INTO DATA(ls_final_key) .

      SELECT MAX( slno ) FROM zpsych_med
       WHERE opd_bill = @ls_final_key-opdbill
       AND zuid = @ls_final_key-zuid
       INTO @DATA(lv_itemno_db).

      SELECT MAX( slno ) FROM @lt_tab AS itemkeys
       WHERE opdbill = @ls_final_key-opdbill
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

        IF lt_tab IS NOT INITIAL .   "Data"
          ls_item-slno = lv_itemno.

        ELSE.
          lv_d = lv_d + 1.
          ls_item-slno = lv_d.
        ENDIF.

*        ls_item-slno = lv_itemno.
        ls_item-opdbill = ls_final_key-opdbill.
        ls_item-zuid = ls_final_key-zuid.
        APPEND VALUE #( %cid = ls_item-%cid  %is_draft = ls_item-%is_draft %key = ls_item-%key  ) TO mapped-zhims_i_presc_psych_med.

      ENDLOOP.
      CLEAR : lv_itemno_db.
    ENDLOOP.
  ENDMETHOD.

  METHOD get_instance_authorizations.

  ENDMETHOD.

  METHOD fetchpreviousdata.

    " Read current draft header data
    READ ENTITIES OF zhims_i_presc_psych IN LOCAL MODE
  ENTITY zhimsiprescpsych
  ALL FIELDS WITH
  CORRESPONDING #( keys ) RESULT DATA(it_data).

    LOOP AT it_data INTO DATA(wa_data).

      IF it_data[ 1 ]-fetchm = 'Yes'.

        SELECT patient_id FROM zopd_bill
        FOR ALL ENTRIES IN @keys
          WHERE opd_bill = @keys-opdbill
          INTO  @DATA(it_pat).
        ENDSELECT.

        SELECT * FROM zpresc_psych
        WHERE patientid  = @it_pat
        INTO TABLE @DATA(it_card).

        SORT it_card BY zcreatedat DESCENDING.

        READ TABLE it_card INDEX 1 INTO DATA(ls_card).

**-------------Child -----------------------------*


        READ ENTITIES OF zhims_i_presc_psych IN LOCAL MODE
        ENTITY zhimsiprescpsych BY \_med
        ALL FIELDS
        WITH CORRESPONDING #( keys )
        RESULT DATA(lt_child).


        SELECT * FROM zpsych_med
        WHERE opd_bill = @ls_card-opd_bill
        INTO TABLE @DATA(it_item).

        SORT it_item BY slno ASCENDING.

*        *---------------------------------------Parent --------------------------------------
        MODIFY ENTITIES OF zhims_i_presc_psych IN LOCAL MODE
           ENTITY zhimsiprescpsych
           UPDATE FIELDS ( occupation maritalstatus education religion primarylanguage accompainedby chiefcomp histprstill allergy infromant infromoth painscrn painscore painmanage
                           pastmedhist familyhist socialhist personalhist currmedi genaralappear
                           mexamspeech mexammood mexamthought mexamassoc mexamabnormal mexammemory
                           mexamorien mexamconcern mexamlanguage mexamknowledge mexamjudgment
                           prodiagnosis treatinves treatmain hosrequir hosstay remarks ifother followdate
                           zdate ztime )

           WITH VALUE #( ( %key      = wa_data-%key
                           %is_draft = wa_data-%is_draft

                           occupation           = ls_card-occupation
                           maritalstatus        = ls_card-marital_status
                           education            = ls_card-education
                           religion             = ls_card-religion
                           primarylanguage      = ls_card-primary_language
                           accompainedby        = ls_card-accompained_by
                           chiefcomp            = ls_card-chief_comp
                           histprstill          = ls_card-hist_prst_ill
                           allergy              = ls_card-allergy
                           infromant            = ls_card-infromant
                           infromoth            = ls_card-infrom_oth
                           painscrn             = ls_card-pain_scrn
                           painscore            = ls_card-pain_score
                           painmanage           = ls_card-pain_manage
                           pastmedhist          = ls_card-past_med_hist
                           familyhist           = ls_card-family_hist
                           socialhist           = ls_card-social_hist
                           personalhist         = ls_card-personal_hist
                           currmedi             = ls_card-curr_medi
                           genaralappear        = ls_card-genaral_appear
                           mexamspeech          = ls_card-mexam_speech
                           mexammood            = ls_card-mexam_mood
                           mexamthought         = ls_card-mexam_thought
                           mexamassoc           = ls_card-mexam_assoc
                           mexamabnormal        = ls_card-mexam_abnormal
                           mexammemory          = ls_card-mexam_memory
                           mexamorien           = ls_card-mexam_orien
                           mexamconcern         = ls_card-mexam_concern
                           mexamlanguage        = ls_card-mexam_language
                           mexamknowledge       = ls_card-mexam_knowledge
                           mexamjudgment        = ls_card-mexam_judgment
                           prodiagnosis         = ls_card-pro_diagnosis
                           treatinves           = ls_card-treat_inves
                           treatmain            = ls_card-treat_main
                           hosrequir            = ls_card-hos_requir
                           hosstay              = ls_card-hos_stay
                           remarks              = ls_card-remarks
                           ifother              = ls_card-ifother
                           followdate           = ls_card-followdate
                           zdate                = ls_card-zdate
                           ztime                = ls_card-ztime
                       %control  = VALUE #(

                           occupation        = if_abap_behv=>mk-on
                           maritalstatus     = if_abap_behv=>mk-on
                           education         = if_abap_behv=>mk-on
                           religion          = if_abap_behv=>mk-on
                           primarylanguage   = if_abap_behv=>mk-on
                           accompainedby     = if_abap_behv=>mk-on
                           chiefcomp         = if_abap_behv=>mk-on
                           histprstill       = if_abap_behv=>mk-on
                           allergy           = if_abap_behv=>mk-on
                           infromant         = if_abap_behv=>mk-on
                           infromoth         = if_abap_behv=>mk-on
                           painscrn          = if_abap_behv=>mk-on
                           painscore         = if_abap_behv=>mk-on
                           painmanage        = if_abap_behv=>mk-on
                           pastmedhist       = if_abap_behv=>mk-on
                           familyhist        = if_abap_behv=>mk-on
                           socialhist        = if_abap_behv=>mk-on
                           personalhist      = if_abap_behv=>mk-on
                           currmedi          = if_abap_behv=>mk-on
                           genaralappear     = if_abap_behv=>mk-on
                           mexamspeech       = if_abap_behv=>mk-on
                           mexammood         = if_abap_behv=>mk-on
                           mexamthought      = if_abap_behv=>mk-on
                           mexamassoc        = if_abap_behv=>mk-on
                           mexamabnormal     = if_abap_behv=>mk-on
                           mexammemory       = if_abap_behv=>mk-on
                           mexamorien        = if_abap_behv=>mk-on
                           mexamconcern      = if_abap_behv=>mk-on
                           mexamlanguage     = if_abap_behv=>mk-on
                           mexamknowledge    = if_abap_behv=>mk-on
                           mexamjudgment     = if_abap_behv=>mk-on
                           prodiagnosis      = if_abap_behv=>mk-on
                           treatinves        = if_abap_behv=>mk-on
                           treatmain         = if_abap_behv=>mk-on
                           hosrequir         = if_abap_behv=>mk-on
                           hosstay           = if_abap_behv=>mk-on
                           zdate             = if_abap_behv=>mk-on
                           ztime             = if_abap_behv=>mk-on
                           remarks           = if_abap_behv=>mk-on
                           ifother           = if_abap_behv=>mk-on
                           followdate        = if_abap_behv=>mk-on

                            ) ) ).
*-----------------------------WORKING CODE -------------------------------------------*

        LOOP AT it_item INTO DATA(ls_item).
          READ TABLE lt_child INTO DATA(ls_child) WITH KEY opdbill = ls_item-opd_bill.

          ls_child-%is_draft  = '01'.
          ls_child-zuid       = wa_data-zuid.
          ls_child-opdbill    = wa_data-opdbill.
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

        MODIFY ENTITIES OF zhims_i_presc_psych IN LOCAL MODE
           ENTITY zhimsiprescpsych
            CREATE BY \_med
              AUTO FILL CID
              FIELDS ( medcinname route dosage value duration zwhen note )
              WITH VALUE #(
                FOR ls_c IN lt_child
                  ( %is_draft = if_abap_behv=>mk-on
                    %key      = wa_data-%key          " parent key
                    %target   = VALUE #(
                      ( %is_draft  = if_abap_behv=>mk-on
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
