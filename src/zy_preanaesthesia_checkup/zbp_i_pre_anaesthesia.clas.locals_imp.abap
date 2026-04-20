CLASS lhc_main DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.

    METHODS get_instance_features FOR INSTANCE FEATURES
      IMPORTING keys REQUEST requested_features FOR main RESULT result.

    METHODS get_instance_authorizations FOR INSTANCE AUTHORIZATION
      IMPORTING keys REQUEST requested_authorizations FOR main RESULT result.

    METHODS get_global_authorizations FOR GLOBAL AUTHORIZATION
      IMPORTING REQUEST requested_authorizations FOR main RESULT result.

    METHODS print_form FOR MODIFY
      IMPORTING keys FOR ACTION main~print_form RESULT result.

    METHODS setpredefined_data FOR DETERMINE ON MODIFY
      IMPORTING keys FOR main~setpredefined_data.

    METHODS:  __json2abap
      IMPORTING
        ir_input_data TYPE data
      CHANGING
        cr_abap_data  TYPE data.

ENDCLASS.

CLASS lhc_main IMPLEMENTATION.

  METHOD get_instance_features.
  TRY.
        DATA(lv_user_bp) = cl_abap_context_info=>get_user_business_partner_id( ).
      CATCH cx_abap_context_info_error.
        "handle exception
    ENDTRY.

    SELECT SINGLE * FROM zauth_admin_tab
    WHERE appname = 'PRE_ANAES'
    AND userid = @lv_user_bp
    INTO @DATA(ls_auth_seritem).

    READ ENTITIES OF zi_pre_anaesthesia IN LOCAL MODE
    ENTITY main ALL FIELDS WITH
    CORRESPONDING #( keys ) RESULT DATA(it_pre).

    LOOP AT it_pre ASSIGNING FIELD-SYMBOL(<fs_pre>).

      APPEND VALUE #(
   %tky = <fs_pre>-%tky

  %action-edit  = COND #( WHEN ls_auth_seritem-updateflag IS NOT INITIAL
                                  THEN if_abap_behv=>fc-o-enabled
                                  ELSE if_abap_behv=>fc-o-disabled )
   %action-print_form  = COND #( WHEN <fs_pre>-%is_draft = if_abap_behv=>mk-off AND ls_auth_seritem-readflag IS NOT INITIAL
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
    WHERE appname = 'PRE_ANAES'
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

  METHOD print_form.

    TYPES: BEGIN OF st_row1,
             medication TYPE zi_pre_anae_drugs-medication,
             dosage     TYPE zi_pre_anae_drugs-dosage,
           END OF st_row1,

           BEGIN OF st_xml,
             pname             TYPE zi_pre_anaesthesia-patientname,
             age               TYPE zi_pre_anaesthesia-age,
             sex               TYPE zi_pre_anaesthesia-sex,
             uhid              TYPE zi_pre_anaesthesia-uhid,
             mdate             TYPE zi_pre_anaesthesia-entrydate,
             mtime             TYPE zi_pre_anaesthesia-entrytime,
             diagnosis         TYPE zi_pre_anaesthesia-diagnosis,
             prop_operation    TYPE zi_pre_anaesthesia-propoperation,
             bpcrt             TYPE zi_pre_anaesthesia-bpcrt,
             hr                TYPE zi_pre_anaesthesia-hr,
             weight            TYPE zi_pre_anaesthesia-weight,
             cb1               TYPE i,
             cb2               TYPE i,
             cb3               TYPE i,
             cb4               TYPE i,
             cb5               TYPE i,
             hgb               TYPE zi_pre_anaesthesia-hgb,
             glucose           TYPE zi_pre_anaesthesia-glucose,
             protein           TYPE zi_pre_anaesthesia-protein,
             hiv               TYPE zi_pre_anaesthesia-hiv,
             xray              TYPE zi_pre_anaesthesia-xray,
             pcv               TYPE zi_pre_anaesthesia-pcv,
             urea              TYPE zi_pre_anaesthesia-urea,
             alb               TYPE zi_pre_anaesthesia-alb,
             hbs               TYPE zi_pre_anaesthesia-hbsag,
             ecg               TYPE zi_pre_anaesthesia-ecg,
             wbc               TYPE zi_pre_anaesthesia-wbc,
             creat             TYPE zi_pre_anaesthesia-creat,
             total_bill        TYPE zi_pre_anaesthesia-totalbill,
             hcv               TYPE zi_pre_anaesthesia-hcv,
             echo              TYPE zi_pre_anaesthesia-echo,
             plate             TYPE zi_pre_anaesthesia-plate,
             na                TYPE zi_pre_anaesthesia-na,
             dir_bill          TYPE zi_pre_anaesthesia-dirbill,
             blood_group       TYPE zi_pre_anaesthesia-bloodgroup,
             stress            TYPE zi_pre_anaesthesia-stress,
             pt                TYPE zi_pre_anaesthesia-pt,
             k                 TYPE zi_pre_anaesthesia-k,
             ldh               TYPE zi_pre_anaesthesia-ldh,
             t3                TYPE zi_pre_anaesthesia-t3,
             other             TYPE zi_pre_anaesthesia-other,
             ptt               TYPE zi_pre_anaesthesia-ptt,
             ca                TYPE zi_pre_anaesthesia-ca,
             alk               TYPE zi_pre_anaesthesia-alkphos,
             t4                TYPE zi_pre_anaesthesia-t4,
             inr               TYPE zi_pre_anaesthesia-inr,
             mg                TYPE zi_pre_anaesthesia-mg,
             amylase           TYPE zi_pre_anaesthesia-amylase,
             tsh               TYPE zi_pre_anaesthesia-tsh,
             cl                TYPE zi_pre_anaesthesia-cl,
             sgot              TYPE zi_pre_anaesthesia-sgot,
             allergies         TYPE zi_pre_anaesthesia-allergies,
             cvs               TYPE zi_pre_anaesthesia-cvs,
             resp              TYPE zi_pre_anaesthesia-resp,
             diabetes          TYPE zi_pre_anaesthesia-diabetes,
             cns               TYPE zi_pre_anaesthesia-medcns,
             renal             TYPE zi_pre_anaesthesia-renal,
             hepatic           TYPE zi_pre_anaesthesia-hepatic,
             physical_activity TYPE zi_pre_anaesthesia-phyactivity,
             med_others        TYPE zi_pre_anaesthesia-medothers,
             anae_past         TYPE zi_pre_anaesthesia-pastanaesthetic,
             airway            TYPE zi_pre_anaesthesia-airway,
             mp_cb1            TYPE i,
             mp_cb2            TYPE i,
             mp_cb3            TYPE i,
             mp_cb4            TYPE i,
             mouth_opening     TYPE zi_pre_anaesthesia-mouthopening,
             mento             TYPE zi_pre_anaesthesia-mentohyoid,
             neck              TYPE zi_pre_anaesthesia-neck,
             teeth             TYPE zi_pre_anaesthesia-teeth,
             lungs             TYPE zi_pre_anaesthesia-lungs,
             heart             TYPE zi_pre_anaesthesia-heart,
             phy_cns           TYPE zi_pre_anaesthesia-phyexamcns,
             preg_yes_cb       TYPE i,
             preg_no_cb        TYPE i,
             preg_na_cb        TYPE i,
             venous            TYPE zi_pre_anaesthesia-venous,
             spine             TYPE zi_pre_anaesthesia-spineexam,
             mac_cb            TYPE i,
             regional_cb       TYPE i,
             ga_ett_cb         TYPE i,
             lma_cb            TYPE i,
             peri_yes_cb       TYPE i,
             peri_no_cb        TYPE i,
             dvt               TYPE zi_pre_anaesthesia-dvt,
             standard_cb       TYPE i,
             high_risk_cb      TYPE i,
             discuss_cb        TYPE i,
             other_instr       TYPE zi_pre_anaesthesia-otherinstr,
             msign             TYPE zi_pre_anaesthesia-signature,
             sign_name         TYPE zi_pre_anaesthesia-name,
             row1              TYPE STANDARD TABLE OF st_row1 WITH DEFAULT KEY,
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
          wa_xml  TYPE st_xml,
          lt_row1 TYPE STANDARD TABLE OF st_row1,
          wa_row1 TYPE st_row1.

    DATA: rs_form            TYPE ty_form_body,
          rs_template        TYPE ty_template_body,
          http_header_fields TYPE if_web_http_request=>name_value_pairs.

    DATA : lv_intake_sum TYPE zde_intake_amt,
           lv_output_sum TYPE zde_intake_amt,
           lv_balance    TYPE zde_intake_amt.

    TRY.
        DATA(time_zone) = cl_abap_context_info=>get_user_time_zone( ).
      CATCH cx_abap_context_info_error.
        "handle exception
    ENDTRY.
    GET TIME STAMP FIELD DATA(systime).
    CONVERT TIME STAMP systime TIME ZONE time_zone INTO TIME DATA(systime_local).
    CONVERT TIME STAMP systime TIME ZONE time_zone INTO DATE DATA(sys_date).

    "Read the data
    READ ENTITIES OF zi_pre_anaesthesia IN LOCAL MODE
    ENTITY main ALL FIELDS WITH
    CORRESPONDING #( keys ) RESULT DATA(it_patient).

    "loop over patient to get the rows from fluid entries
    LOOP AT it_patient ASSIGNING FIELD-SYMBOL(<fs_patient>).

      wa_xml-pname = <fs_patient>-patientname .
      wa_xml-age = <fs_patient>-age .
      wa_xml-sex = <fs_patient>-sex .
      wa_xml-uhid = <fs_patient>-uhid .
      wa_xml-mdate = <fs_patient>-entrydate .
      wa_xml-mtime = <fs_patient>-entrytime .
      wa_xml-diagnosis = <fs_patient>-diagnosis .
      wa_xml-prop_operation = <fs_patient>-propoperation .
      wa_xml-bpcrt = <fs_patient>-bpcrt .
      wa_xml-hr = <fs_patient>-hr .
      wa_xml-weight = <fs_patient>-weight .
      wa_xml-hgb = <fs_patient>-hgb .
      wa_xml-glucose = <fs_patient>-glucose .
      wa_xml-protein = <fs_patient>-protein .
      wa_xml-hiv = <fs_patient>-hiv .
      wa_xml-xray = <fs_patient>-xray .
      wa_xml-pcv = <fs_patient>-pcv .
      wa_xml-urea = <fs_patient>-urea .
      wa_xml-alb = <fs_patient>-alb .
      wa_xml-hbs = <fs_patient>-hbsag .
      wa_xml-ecg = <fs_patient>-ecg .
      wa_xml-wbc = <fs_patient>-wbc .
      wa_xml-creat = <fs_patient>-creat .
      wa_xml-total_bill = <fs_patient>-totalbill .
      wa_xml-hcv = <fs_patient>-hcv .
      wa_xml-echo = <fs_patient>-echo .
      wa_xml-plate = <fs_patient>-plate .
      wa_xml-na = <fs_patient>-na .
      wa_xml-dir_bill = <fs_patient>-dirbill .
      wa_xml-blood_group = <fs_patient>-bloodgroup .
      wa_xml-stress = <fs_patient>-stress .
      wa_xml-pt = <fs_patient>-pt .
      wa_xml-k = <fs_patient>-k .
      wa_xml-ldh = <fs_patient>-ldh .
      wa_xml-t3 = <fs_patient>-t3 .
      wa_xml-other = <fs_patient>-other .
      wa_xml-ptt = <fs_patient>-ptt .
      wa_xml-ca = <fs_patient>-ca .
      wa_xml-alk = <fs_patient>-alkphos .
      wa_xml-t4 = <fs_patient>-t4 .
      wa_xml-inr = <fs_patient>-inr .
      wa_xml-mg = <fs_patient>-mg .
      wa_xml-amylase = <fs_patient>-amylase .
      wa_xml-tsh = <fs_patient>-tsh .
      wa_xml-cl = <fs_patient>-cl .
      wa_xml-sgot = <fs_patient>-sgot .
      wa_xml-allergies = <fs_patient>-allergies .
      wa_xml-cvs = <fs_patient>-cvs .
      wa_xml-resp = <fs_patient>-resp .
      wa_xml-diabetes = <fs_patient>-diabetes .
      wa_xml-cns = <fs_patient>-medcns .
      wa_xml-renal = <fs_patient>-renal .
      wa_xml-hepatic = <fs_patient>-hepatic .
      wa_xml-physical_activity = <fs_patient>-phyactivity .
      wa_xml-med_others = <fs_patient>-medothers .
      wa_xml-anae_past = <fs_patient>-pastanaesthetic .
      wa_xml-airway = <fs_patient>-airway .
      wa_xml-mouth_opening = <fs_patient>-mouthopening .
      wa_xml-mento = <fs_patient>-mentohyoid .
      wa_xml-neck = <fs_patient>-neck .
      wa_xml-teeth = <fs_patient>-teeth .
      wa_xml-lungs = <fs_patient>-lungs .
      wa_xml-heart = <fs_patient>-heart .
      wa_xml-phy_cns = <fs_patient>-phyexamcns .
      wa_xml-venous = <fs_patient>-venous .
      wa_xml-spine = <fs_patient>-spineexam .
      wa_xml-dvt = <fs_patient>-dvt .
      wa_xml-other_instr = <fs_patient>-otherinstr .
      wa_xml-msign = <fs_patient>-signature .
      wa_xml-sign_name = <fs_patient>-name .

      wa_xml-cb1 = COND #( WHEN <fs_patient>-phystat EQ 1 THEN 1 ).
      wa_xml-cb2 = COND #( WHEN <fs_patient>-phystat EQ 2 THEN 1 ).
      wa_xml-cb3 = COND #( WHEN <fs_patient>-phystat EQ 3 THEN 1 ).
      wa_xml-cb4 = COND #( WHEN <fs_patient>-phystat EQ 4 THEN 1 ).
      wa_xml-cb5 = COND #( WHEN <fs_patient>-phystat EQ 5 THEN 1 ).

      wa_xml-mp_cb1 = COND #( WHEN <fs_patient>-mp EQ 1 THEN 1 ).
      wa_xml-mp_cb2 = COND #( WHEN <fs_patient>-mp EQ 2 THEN 1 ).
      wa_xml-mp_cb3 = COND #( WHEN <fs_patient>-mp EQ 3 THEN 1 ).
      wa_xml-mp_cb4 = COND #( WHEN <fs_patient>-mp EQ 4 THEN 1 ).

      wa_xml-preg_yes_cb = COND #( WHEN <fs_patient>-pregnant EQ 'YES' THEN 1 ).
      wa_xml-preg_no_cb  = COND #( WHEN <fs_patient>-pregnant  EQ 'NO' THEN 1 ).
      wa_xml-preg_na_cb  = COND #( WHEN <fs_patient>-pregnant  EQ 'NA' THEN 1 ).

      wa_xml-mac_cb      = COND #( WHEN <fs_patient>-anaestheticplan EQ 'MAC' THEN 1 ).
      wa_xml-regional_cb = COND #( WHEN <fs_patient>-anaestheticplan EQ 'REGIONAL' THEN 1 ).
      wa_xml-ga_ett_cb   = COND #( WHEN <fs_patient>-anaestheticplan EQ 'GA ETT' THEN 1 ).
      wa_xml-lma_cb      = COND #( WHEN <fs_patient>-anaestheticplan EQ 'LMA' THEN 1 ).

      wa_xml-peri_yes_cb = COND #( WHEN <fs_patient>-periop EQ 'YES' THEN 1 ).
      wa_xml-peri_no_cb  = COND #( WHEN <fs_patient>-periop  EQ 'NO' THEN 1 ).

      wa_xml-standard_cb = COND #( WHEN <fs_patient>-postop EQ 'STANDARD' THEN 1 ).
      wa_xml-high_risk_cb = COND #( WHEN <fs_patient>-postop EQ 'HIGH RISK' THEN 1 ).
      wa_xml-discuss_cb   = COND #( WHEN <fs_patient>-postop EQ 'DISCUSSED' THEN 1 ).


      SELECT medication,dosage FROM zpre_anae_drugs WHERE zuuid = @<fs_patient>-zuuid
              INTO TABLE @DATA(lt_drugs).

      LOOP AT lt_drugs ASSIGNING FIELD-SYMBOL(<ls_drugs>).
        APPEND INITIAL LINE TO lt_row1 ASSIGNING FIELD-SYMBOL(<ls_row1>).
        <ls_row1>-medication = <ls_drugs>-medication.
        <ls_row1>-dosage = <ls_drugs>-dosage.
      ENDLOOP.


      MOVE-CORRESPONDING lt_row1 TO wa_xml-row1.

      DATA(lo_xml_conv2) = cl_sxml_string_writer=>create( type = if_sxml=>co_xt_xml10 ).
      CALL TRANSFORMATION ztrans_pre_anae_checkup SOURCE root = wa_xml  RESULT XML lo_xml_conv2.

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
            cl_http_destination_provider=>create_by_url( 'https://adsrestapi-formsprocessing.cfapps.us10.hana.ondemand.com/v1/forms/ZPRE_ANAESTHESIA_CHECKUP' ).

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
            cl_http_destination_provider=>create_by_url( 'https://adsrestapi-formsprocessing.cfapps.us10.hana.ondemand.com/v1/forms/ZPRE_ANAESTHESIA_CHECKUP/templates/ZPRE_ANAESTHESIA_CHECKUP' ).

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

      <fs_patient>-attachment = lv_pdf.
      <fs_patient>-mimetype = 'APPLICATION/PDF'.

      CONCATENATE 'Pre Anaethesia Checkup_' <fs_patient>-admid '_' <fs_patient>-entrydate  '.PDF' INTO <fs_patient>-filename.

      MODIFY ENTITIES OF zi_pre_anaesthesia IN LOCAL MODE
      ENTITY main
      UPDATE FIELDS (  attachment mimetype filename )
      WITH CORRESPONDING #( it_patient )
      REPORTED DATA(report_pdf)
      FAILED DATA(failed_pdf).

*    "Read changed data for action result
      READ ENTITIES OF zi_pre_anaesthesia IN LOCAL MODE
      ENTITY main
      ALL FIELDS WITH
      CORRESPONDING #( keys )
      RESULT DATA(dis).

      result = VALUE #( FOR diss IN dis
               ( %tky   = diss-%tky
                 %param = diss ) ).

    ENDLOOP. "loop over it_patient


  ENDMETHOD.

  METHOD setpredefined_data.

    READ ENTITIES OF zi_pre_anaesthesia IN LOCAL MODE
    ENTITY main ALL FIELDS WITH
    CORRESPONDING #( keys ) RESULT DATA(it_patient).

    LOOP AT it_patient ASSIGNING FIELD-SYMBOL(<fs_data>).
      SELECT SINGLE
                   FROM zipd_adm
                   FIELDS full_name, zage, zgender,patient_id
                   WHERE
                   adm_id = @<fs_data>-admid INTO @DATA(ls_data).

      MODIFY ENTITIES OF zi_pre_anaesthesia IN LOCAL MODE
      ENTITY main
      UPDATE FIELDS ( patientname age sex uhid  )
      WITH VALUE #( ( %key = <fs_data>-%key
                       %is_draft = <fs_data>-%is_draft
                       patientname           = ls_data-full_name
                       age             = ls_data-zage
                       sex             = ls_data-zgender
                       uhid           =  ls_data-patient_id
            %control  = VALUE #(
                        patientname        = if_abap_behv=>mk-on
                        age                = if_abap_behv=>mk-on
                        sex                = if_abap_behv=>mk-on
                        uhid               = if_abap_behv=>mk-on
                        ) ) ).
    ENDLOOP.


  ENDMETHOD.

ENDCLASS.
