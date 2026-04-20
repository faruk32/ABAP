CLASS lhc_shiftchange DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.

    METHODS get_instance_features FOR INSTANCE FEATURES
      IMPORTING keys REQUEST requested_features FOR shiftchange RESULT result.

    METHODS get_instance_authorizations FOR INSTANCE AUTHORIZATION
      IMPORTING keys REQUEST requested_authorizations FOR shiftchange RESULT result.

    METHODS get_global_authorizations FOR GLOBAL AUTHORIZATION
      IMPORTING REQUEST requested_authorizations FOR shiftchange RESULT result.

    METHODS print_form FOR MODIFY
      IMPORTING keys FOR ACTION shiftchange~print_form.

    METHODS setpredefined_data FOR DETERMINE ON MODIFY
      IMPORTING keys FOR shiftchange~setpredefined_data.

    METHODS sysdate FOR DETERMINE ON MODIFY
      IMPORTING keys FOR shiftchange~sysdate.
    METHODS validatemandatory FOR VALIDATE ON SAVE
      IMPORTING keys FOR shiftchange~validatemandatory.
    METHODS aspecify_visibility FOR DETERMINE ON MODIFY
      IMPORTING keys FOR shiftchange~aspecify_visibility.

    METHODS ispecify_visibility FOR DETERMINE ON MODIFY
      IMPORTING keys FOR shiftchange~ispecify_visibility.

    METHODS rspecify_visibility FOR DETERMINE ON MODIFY
      IMPORTING keys FOR shiftchange~rspecify_visibility.

    METHODS:  __json2abap
      IMPORTING
        ir_input_data TYPE data
      CHANGING
        cr_abap_data  TYPE data.

ENDCLASS.

CLASS lhc_shiftchange IMPLEMENTATION.

  METHOD get_instance_features.

    TRY.
        DATA(lv_user_bp) = cl_abap_context_info=>get_user_business_partner_id( ).
      CATCH cx_abap_context_info_error.
        "handle exception
    ENDTRY.

    SELECT SINGLE * FROM zauth_admin_tab
    WHERE appname = 'SHIFT_CHNG'
    AND userid = @lv_user_bp
    INTO @DATA(ls_auth_seritem).

    READ ENTITIES OF zshift_i_chng IN LOCAL MODE
    ENTITY shiftchange ALL FIELDS WITH
    CORRESPONDING #( keys ) RESULT DATA(it_patient).

    LOOP AT it_patient ASSIGNING FIELD-SYMBOL(<fs_patient>).

      APPEND VALUE #(
   %tky = <fs_patient>-%tky

  %action-edit  = COND #( WHEN ls_auth_seritem-updateflag IS NOT INITIAL
                                  THEN if_abap_behv=>fc-o-enabled
                                  ELSE if_abap_behv=>fc-o-disabled )
   %action-print_form  = COND #( WHEN <fs_patient>-%is_draft = if_abap_behv=>mk-off AND ls_auth_seritem-readflag IS NOT INITIAL
                                  THEN if_abap_behv=>fc-o-enabled
                                  ELSE if_abap_behv=>fc-o-disabled )
  %delete = COND #(  WHEN ls_auth_seritem-deleteflag IS NOT INITIAL
                                  THEN if_abap_behv=>fc-o-enabled
                                  ELSE if_abap_behv=>fc-o-disabled )
   ) TO result.

    ENDLOOP.


  ENDMETHOD.

  METHOD get_instance_authorizations.
  ENDMETHOD.

  METHOD get_global_authorizations.

    TRY.
        DATA(lv_user_bp) = cl_abap_context_info=>get_user_business_partner_id( ).
      CATCH cx_abap_context_info_error.
        ""handle exception
    ENDTRY.
    SELECT SINGLE * FROM zauth_admin_tab
    WHERE appname = 'SHIFT_CHNG'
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

  METHOD print_form.
    TYPES : BEGIN OF st_xml,
              patientname               TYPE zpatient_name,
              consultants               TYPE zdoctorname,
              uhid                      TYPE zpatient_id,
              age                       TYPE zage,
              gender                    TYPE zgender,
              weight                    TYPE zde_weight,
              time                      TYPE ztime,
              date                      TYPE zdate,
              adm_dt                    TYPE zdate,
              shift_head                TYPE zde_shift1,
              diagnosis                 TYPE zchar500,
              present_complaint         TYPE zchar500,
              chief_complaint           TYPE zchar500,
              medical_history           TYPE zchar500,
              f_asse_score              TYPE zde_char3,
              dvt_score                 TYPE zde_char3,
              braden_score              TYPE zde_char3,
              res_pre_yes               TYPE i,
              res_pre_no                TYPE i,
              res_pre_specify           TYPE zde_specify,
              inf_diesease_yes          TYPE i,
              inf_diesease_no           TYPE i,
              inf_diesease_specify      TYPE zde_specify,
              inf_diesease_precau       TYPE zchar500,
              vital_sign_yes            TYPE i,
              vital_sign_no             TYPE i,
              pain_score                TYPE zde_char3,
              re_assm_yes               TYPE i,
              re_assm_no                TYPE i,
              ocs                       TYPE zde_char3,
              allergy_yes               TYPE i,
              allergy_no                TYPE i,
              assmnt_allergy_specify    TYPE zde_specify,
              diet                      TYPE zde_char50,
              abn_sympt                 TYPE zde_char100,
              abn_sympt_action          TYPE zde_char100,
              new_sympt                 TYPE zde_char100,
              new_sympt_action          TYPE zde_char100,
              blood_sugars              TYPE zde_char50,
              pal_dress_yes             TYPE i,
              pal_dress_no              TYPE i,
              lab_inv_res_clear         TYPE zde_char100,
              lab_inv_res_clear_pending TYPE zde_char100,
              rad_inv_res_clear         TYPE zde_char100,
              rad_inv_res_clear_pending TYPE zde_char100,
              in_breakfast              TYPE zde_char50,
              in_lunch                  TYPE zde_char50,
              in_dinner                 TYPE zde_char50,
              iv_drips_yes              TYPE i,
              iv_drips_no               TYPE i,
              iv_drops_min              TYPE zde_char20,
              infusions                 TYPE zde_char50,
              out_urine                 TYPE zde_char60,
              stools_yes                TYPE i,
              stools_no                 TYPE i,
              emesis_yes                TYPE i,
              emesis_no                 TYPE i,
              drains_yes                TYPE i,
              drains_no                 TYPE i,
              ost_bag_yes               TYPE i,
              ost_bag_no                TYPE i,
              goals                     TYPE zde_char200,
              referrals                 TYPE zde_char200,
              proc_ot_cl_yes            TYPE i,
              proc_ot_cl_no             TYPE i,
              lab_inves                 TYPE zde_char200,
              radio_inves               TYPE zde_char200,
              dis_needs                 TYPE zde_char200,
              dis_dt_plan               TYPE zde_char50,
              reco_others               TYPE zde_char50,
              handover_yes              TYPE i,
              handover_no               TYPE i,
              handover_by               TYPE zde_char20,
              handover_give_time        TYPE ztime,
              handover_recv_by          TYPE zde_char20,
              handover_recv_time        TYPE ztime,
            END OF st_xml,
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
    DATA: lv_cdate TYPE datum .

    DATA: ls_cookies TYPE if_web_http_request=>cookies .
    DATA: base64encoder TYPE REF TO cl_web_http_utility.
    DATA(demo_mode) = abap_false.

    DATA http_header_fields  TYPE if_web_http_request=>name_value_pairs  .
    DATA tpuser TYPE string.
    DATA tppassword TYPE string.
    DATA temp_keys LIKE keys.

    DATA: lt_xml TYPE STANDARD TABLE OF st_xml,
          wa_xml TYPE st_xml.

    TRY.
        DATA(time_zone) = cl_abap_context_info=>get_user_time_zone( ).
      CATCH cx_abap_context_info_error.
        "handle exception
    ENDTRY.
    GET TIME STAMP FIELD DATA(systime).
    CONVERT TIME STAMP systime TIME ZONE time_zone INTO TIME DATA(systime_local).
    CONVERT TIME STAMP systime TIME ZONE time_zone INTO DATE DATA(sys_date).

    READ ENTITIES OF zshift_i_chng IN LOCAL MODE
    ENTITY shiftchange ALL FIELDS WITH
    CORRESPONDING #( keys ) RESULT DATA(it_shift).

    LOOP AT it_shift ASSIGNING FIELD-SYMBOL(<fs_shift>).

      wa_xml-patientname =  <fs_shift>-patientname.
      wa_xml-consultants = <fs_shift>-consultant.
      wa_xml-uhid        = <fs_shift>-patientid.
      wa_xml-age         = <fs_shift>-age.
      wa_xml-gender        = <fs_shift>-gender.
      wa_xml-time       = <fs_shift>-shifttime.
      wa_xml-date       = <fs_shift>-shiftdate.
      wa_xml-adm_dt     = <fs_shift>-admdate.
      wa_xml-shift_head  = <fs_shift>-shift.
      wa_xml-diagnosis      = <fs_shift>-diagnosis.
      wa_xml-present_complaint  = <fs_shift>-pcomplaints.
      wa_xml-chief_complaint    = <fs_shift>-ccomplaints.
      wa_xml-medical_history   = <fs_shift>-medical.
      wa_xml-f_asse_score     = <fs_shift>-fallscore.
      wa_xml-dvt_score       = <fs_shift>-dvtscore.
      wa_xml-braden_score   = <fs_shift>-bradenscore.
      wa_xml-res_pre_yes     = COND #( WHEN <fs_shift>-restraint EQ 'YES' THEN 1 ELSE 0 ).
      wa_xml-res_pre_no     = COND #( WHEN <fs_shift>-restraint EQ 'NO' THEN 1 ELSE 0 ).
      wa_xml-res_pre_specify  = <fs_shift>-rspecify.
      wa_xml-inf_diesease_yes   = COND #( WHEN <fs_shift>-infection EQ 'YES' THEN 1 ELSE 0 ) .
      wa_xml-inf_diesease_no        = COND #( WHEN <fs_shift>-infection EQ 'NO' THEN 1 ELSE 0 ).
      wa_xml-inf_diesease_specify     = <fs_shift>-ispecify.
      wa_xml-inf_diesease_precau      = <fs_shift>-precaution.
      wa_xml-vital_sign_yes           = COND #( WHEN <fs_shift>-vitalsign EQ 'YES' THEN 1 ELSE 0 ).
      wa_xml-vital_sign_no            = COND #( WHEN <fs_shift>-vitalsign EQ 'NO' THEN 1 ELSE 0 ).
      wa_xml-pain_score             = <fs_shift>-painscore.
      wa_xml-re_assm_yes         = COND #( WHEN <fs_shift>-reassessment EQ 'YES' THEN 1 ELSE 0 ).
      wa_xml-re_assm_no       = COND #( WHEN <fs_shift>-reassessment EQ 'NO' THEN 1 ELSE 0 ).
      wa_xml-ocs              = <fs_shift>-gcs.
      wa_xml-allergy_yes       = COND #( WHEN <fs_shift>-allergy EQ 'YES' THEN 1 ELSE 0 ).
      wa_xml-allergy_no         = COND #( WHEN <fs_shift>-allergy EQ 'NO' THEN 1 ELSE 0 ).
      wa_xml-assmnt_allergy_specify   = <fs_shift>-aspecify.
      wa_xml-diet                    = <fs_shift>-diet.
      wa_xml-abn_sympt            = <fs_shift>-abnormal.
      wa_xml-abn_sympt_action     = <fs_shift>-abnormnalaction.
      wa_xml-new_sympt           = <fs_shift>-newsigns.
      wa_xml-new_sympt_action      = <fs_shift>-signaction.
      wa_xml-blood_sugars           = <fs_shift>-blood.
      wa_xml-pal_dress_yes            = COND #( WHEN <fs_shift>-ivline EQ 'YES' THEN 1 ELSE 0 ).
      wa_xml-pal_dress_no             = COND #( WHEN <fs_shift>-ivline EQ 'NO' THEN 1 ELSE 0 ).
      wa_xml-lab_inv_res_clear        = <fs_shift>-labinvest.
      wa_xml-lab_inv_res_clear_pending = <fs_shift>-labpending.
      wa_xml-rad_inv_res_clear        = <fs_shift>-radiology.
      wa_xml-rad_inv_res_clear_pending = <fs_shift>-radiopending.
      wa_xml-in_breakfast             = <fs_shift>-intake.
      wa_xml-in_lunch               = <fs_shift>-lunch.
      wa_xml-in_dinner               = <fs_shift>-dinner.
      wa_xml-iv_drips_yes           = COND #( WHEN  <fs_shift>-ivdrips EQ 'YES' THEN 1 ELSE 0 ).
      wa_xml-iv_drips_no           = COND #( WHEN <fs_shift>-ivdrips EQ 'NO' THEN 1 ELSE 0 ).
      wa_xml-iv_drops_min         = <fs_shift>-ivdrops.
      wa_xml-infusions           = <fs_shift>-infusion.
      wa_xml-out_urine          = <fs_shift>-urine.
      wa_xml-stools_yes          = COND #( WHEN <fs_shift>-stools EQ 'YES' THEN 1 ELSE 0 ).
      wa_xml-stools_no           = COND #( WHEN <fs_shift>-stools EQ 'NO' THEN 1 ELSE 0 ).
      wa_xml-emesis_yes               = COND #( WHEN <fs_shift>-emesis EQ 'YES' THEN 1 ELSE 0 ).
      wa_xml-emesis_no                 = COND #( WHEN <fs_shift>-emesis EQ 'NO' THEN 1 ELSE 0 ).
      wa_xml-drains_yes               = COND #( WHEN <fs_shift>-drains EQ 'YES' THEN 1 ELSE 0 ).
      wa_xml-drains_no                = COND #( WHEN <fs_shift>-drains EQ 'NO' THEN 1 ELSE 0 ).
      wa_xml-ost_bag_yes             = COND #( WHEN <fs_shift>-ostomy EQ 'YES' THEN 1 ELSE 0 ).
      wa_xml-ost_bag_no             = COND #( WHEN <fs_shift>-ostomy EQ 'NO' THEN 1 ELSE 0 ).
      wa_xml-goals                 = <fs_shift>-goals.
      wa_xml-referrals            = <fs_shift>-referral.
      wa_xml-proc_ot_cl_yes       = COND #( WHEN <fs_shift>-procedures EQ 'YES' THEN 1 ELSE 0 ).
      wa_xml-proc_ot_cl_no        = COND #( WHEN <fs_shift>-procedures EQ 'NO' THEN 1 ELSE 0 ).
      wa_xml-lab_inves             = <fs_shift>-investigation.
      wa_xml-radio_inves          = <fs_shift>-radioinvest.
      wa_xml-dis_needs              = <fs_shift>-discharge.
      wa_xml-dis_dt_plan          = <fs_shift>-dischargeplanned.
      wa_xml-reco_others           = <fs_shift>-other.
      wa_xml-handover_yes = COND #( WHEN <fs_shift>-handover EQ 'YES' THEN 1 ELSE 0 ).
      wa_xml-handover_no = COND #( WHEN <fs_shift>-handover EQ 'NO' THEN 1 ELSE 0 ).
      wa_xml-handover_by = <fs_shift>-HandOverGivenBy.
      wa_xml-handover_give_time = <fs_shift>-HandOverGivenTime.
      wa_xml-handover_recv_by = <fs_shift>-HandOverRcvBy.
      wa_xml-handover_recv_time = <fs_shift>-HandOverRcvTime.

      DATA(lo_xml_conv2) = cl_sxml_string_writer=>create( type = if_sxml=>co_xt_xml10 ).
      CALL TRANSFORMATION zshift_trans_chng SOURCE root = wa_xml  RESULT XML lo_xml_conv2.

      DATA(ls_output_pres) = lo_xml_conv2->get_output(  ).


      TRY.
          "create HTTP destination by URL; API end point for API sand box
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

      TRY.
          "create http destination by url; API endpoint for API sandbox
          DATA(lo_http_destination2_pres) =
            cl_http_destination_provider=>create_by_url( 'https://adsrestapi-formsprocessing.cfapps.us10.hana.ondemand.com/v1/forms/ZSHIFT_CHANGE_FORM' ).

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
          "create HTTP destination by URL; API End Point for API sand box
          DATA(lo_http_destination3_pres) =
    cl_http_destination_provider=>create_by_url( 'https://adsrestapi-formsprocessing.cfapps.us10.hana.ondemand.com/v1/forms/ZSHIFT_CHANGE_FORM/templates/ZSHIFT_CHANGE_FORM' ).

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

        CATCH cx_fp_ads_util INTO DATA(lx_fp_ads_util).
          DATA(pdf_error) = lx_fp_ads_util->get_longtext(  ).
          "handle exception
      ENDTRY.

      <fs_shift>-attachment = lv_pdf.
      <fs_shift>-mimetype = 'APPLICATION/PDF'.

      CONCATENATE 'Shift Change Handoff' <fs_shift>-patientid  '.PDF' INTO <fs_shift>-filename.

      MODIFY ENTITIES OF zshift_i_chng IN LOCAL MODE
      ENTITY shiftchange
      UPDATE FIELDS (  attachment mimetype filename )
      WITH CORRESPONDING #( it_shift )
      REPORTED DATA(report_pdf)
      FAILED DATA(failed_pdf).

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

    READ ENTITIES OF zshift_i_chng IN LOCAL MODE
    ENTITY shiftchange ALL FIELDS WITH
    CORRESPONDING #( keys ) RESULT DATA(it_patient).

    LOOP AT it_patient INTO DATA(wa_patient).
      SELECT SINGLE * FROM zshift_i_patient_reg WHERE patientid = @wa_patient-patientid INTO @DATA(ls_patient).

      MODIFY ENTITIES OF zshift_i_chng IN LOCAL MODE
   ENTITY shiftchange
   UPDATE FIELDS ( patientname gender patientid age consultant admdate )

         WITH VALUE #( ( %key = wa_patient-%key
                   %is_draft = wa_patient-%is_draft
                   patientname      = ls_patient-fullname
                   age              = ls_patient-age
                   gender           = ls_patient-gender
                   consultant       = ls_patient-admunder
                   admdate          = ls_patient-admdate

        %control  = VALUE #(
                    patientname      = if_abap_behv=>mk-on
                    gender           = if_abap_behv=>mk-on
                    patientid        = if_abap_behv=>mk-on
                    age              = if_abap_behv=>mk-on
                    consultant       = if_abap_behv=>mk-on
                    admdate          = if_abap_behv=>mk-on
                    ) ) ).
    ENDLOOP.

  ENDMETHOD.

  METHOD sysdate.

    READ ENTITIES OF zshift_i_chng IN LOCAL MODE
 ENTITY  shiftchange
 ALL FIELDS WITH CORRESPONDING #( keys ) RESULT DATA(it_shift).
    LOOP AT it_shift INTO DATA(wa_shift).
      TRY.
          DATA(time_zone) = cl_abap_context_info=>get_user_time_zone( ).
        CATCH cx_abap_context_info_error.
          "handle exception
      ENDTRY.
      GET TIME STAMP FIELD DATA(systime).
      CONVERT TIME STAMP systime TIME ZONE time_zone INTO TIME DATA(systime_local).
      CONVERT TIME STAMP systime TIME ZONE time_zone INTO DATE DATA(systime_date).
      MODIFY ENTITY IN LOCAL MODE zshift_i_chng
         UPDATE FIELDS ( shiftdate shifttime  )
         WITH VALUE #( ( %key = wa_shift-%key
                         %is_draft = wa_shift-%is_draft
                         shiftdate = systime_date
                         shifttime = systime_local
                     %control = VALUE #(
                    shiftdate    = if_abap_behv=>mk-on
                    shifttime    = if_abap_behv=>mk-on
                   ) ) ) .
    ENDLOOP.


  ENDMETHOD.

  METHOD validatemandatory.

    READ ENTITIES OF zshift_i_chng IN LOCAL MODE
        ENTITY  shiftchange
        ALL FIELDS WITH CORRESPONDING #( keys ) RESULT DATA(it_shift).

    LOOP AT it_shift INTO DATA(wa_shift).

      IF wa_shift-diagnosis IS INITIAL OR
         wa_shift-pcomplaints IS INITIAL OR
         wa_shift-ccomplaints     IS INITIAL OR
         wa_shift-medical         IS INITIAL OR
         wa_shift-precaution      IS INITIAL OR
         wa_shift-goals           IS INITIAL OR
         wa_shift-referral        IS INITIAL OR
         wa_shift-abnormal        IS INITIAL OR
         wa_shift-abnormnalaction IS INITIAL OR
         wa_shift-newsigns        IS INITIAL OR
         wa_shift-signaction      IS INITIAL OR
         wa_shift-labinvest       IS INITIAL OR
         wa_shift-labpending      IS INITIAL OR
         wa_shift-radiology       IS INITIAL OR
         wa_shift-radiopending    IS INITIAL OR
         wa_shift-investigation   IS INITIAL OR
         wa_shift-radioinvest     IS INITIAL OR
         wa_shift-discharge       IS INITIAL.

        APPEND VALUE #(
 %key = wa_shift-%key
 %msg = new_message_with_text(
text = 'Please fill all the mandatory fields.'
severity = if_abap_behv_message=>severity-error
)
) TO reported-shiftchange.
        APPEND VALUE #(
              %key = wa_shift-%key
           ) TO failed-shiftchange.

      ELSE.
        IF wa_shift-restraint = 'YES' AND wa_shift-rspecify IS INITIAL.

          APPEND VALUE #(
%key = wa_shift-%key
%msg = new_message_with_text(
text = 'Please specify the description for restraint precautions.'
severity = if_abap_behv_message=>severity-error
)
) TO reported-shiftchange.
          APPEND VALUE #(
                %key = wa_shift-%key
             ) TO failed-shiftchange.

        ENDIF.
      ENDIF.
    ENDLOOP.


  ENDMETHOD.

  METHOD aspecify_visibility.

    DATA: lt_update TYPE TABLE FOR UPDATE zshift_i_chng.

    READ ENTITIES OF zshift_i_chng IN LOCAL MODE
  ENTITY shiftchange ALL FIELDS WITH
  CORRESPONDING #( keys ) RESULT DATA(it_incidents).

    lt_update = VALUE #( FOR ls_incidents IN it_incidents (
  %tky = ls_incidents-%tky
  aspecbool = xsdbool( ls_incidents-allergy <> 'YES' )
  %control = VALUE #( aspecbool = if_abap_behv=>mk-on ) ) ).


    MODIFY ENTITIES OF zshift_i_chng IN LOCAL MODE
    ENTITY shiftchange UPDATE FROM lt_update.

  ENDMETHOD.

  METHOD ispecify_visibility.

    DATA: lt_update TYPE TABLE FOR UPDATE zshift_i_chng.

    READ ENTITIES OF zshift_i_chng IN LOCAL MODE
  ENTITY shiftchange ALL FIELDS WITH
  CORRESPONDING #( keys ) RESULT DATA(it_incidents).

    lt_update = VALUE #( FOR ls_incidents IN it_incidents (
  %tky = ls_incidents-%tky
  ispecbool = xsdbool( ls_incidents-infection <> 'YES' )
  %control = VALUE #( ispecbool = if_abap_behv=>mk-on ) ) ).


    MODIFY ENTITIES OF zshift_i_chng IN LOCAL MODE
    ENTITY shiftchange UPDATE FROM lt_update.

  ENDMETHOD.

  METHOD rspecify_visibility.

    DATA: lt_update TYPE TABLE FOR UPDATE zshift_i_chng.

    READ ENTITIES OF zshift_i_chng IN LOCAL MODE
  ENTITY shiftchange ALL FIELDS WITH
  CORRESPONDING #( keys ) RESULT DATA(it_incidents).

    lt_update = VALUE #( FOR ls_incidents IN it_incidents (
  %tky = ls_incidents-%tky
  rspecbool = xsdbool( ls_incidents-restraint <> 'YES' )
  %control = VALUE #( rspecbool = if_abap_behv=>mk-on ) ) ).


    MODIFY ENTITIES OF zshift_i_chng IN LOCAL MODE
    ENTITY shiftchange UPDATE FROM lt_update.

  ENDMETHOD.

ENDCLASS.
