CLASS lhc_Blood DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.

    METHODS get_instance_authorizations FOR INSTANCE AUTHORIZATION
      IMPORTING keys REQUEST requested_authorizations FOR Blood RESULT result.

    METHODS get_instance_features FOR INSTANCE FEATURES
      IMPORTING keys REQUEST requested_features FOR Blood RESULT result.

    METHODS get_global_authorizations FOR GLOBAL AUTHORIZATION
      IMPORTING REQUEST requested_authorizations FOR Blood RESULT result.

    METHODS setpredefined_data FOR DETERMINE ON MODIFY
      IMPORTING keys FOR Blood~setpredefined_data.

    METHODS print_form FOR MODIFY
      IMPORTING keys FOR ACTION Blood~print_form RESULT result.

    METHODS:  __json2abap
      IMPORTING
        ir_input_data TYPE data
      CHANGING
        cr_abap_data  TYPE data.

ENDCLASS.

CLASS lhc_Blood IMPLEMENTATION.

  METHOD get_instance_authorizations.
  ENDMETHOD.

  METHOD get_global_authorizations.
  ENDMETHOD.

  METHOD get_instance_features.
  ENDMETHOD.

  METHOD setpredefined_data.

    TRY.
        DATA(time_zone) = cl_abap_context_info=>get_user_time_zone( ).
      CATCH cx_abap_context_info_error.
        "handle exception
    ENDTRY.
    GET TIME STAMP FIELD DATA(systime).
    CONVERT TIME STAMP systime TIME ZONE time_zone INTO TIME DATA(systime_local) DATE DATA(sysdate_local).

    READ ENTITIES OF zblood_i_product IN LOCAL MODE
       ENTITY blood ALL FIELDS WITH
      CORRESPONDING #( keys ) RESULT DATA(it_blood).

    LOOP AT it_blood ASSIGNING FIELD-SYMBOL(<fs_blood>).
      IF <fs_blood>-patienid IS NOT INITIAL.
        SELECT SINGLE patient_id, full_name, zage, zgender, adm_date, adm_under FROM zipd_adm WHERE adm_id = @<fs_blood>-patienid INTO @DATA(ls_blood).


        MODIFY ENTITIES OF zblood_i_product IN LOCAL MODE
        ENTITY blood UPDATE FIELDS ( PatienId patiennm age consultant zdate ztime )
        WITH VALUE #( ( %key = <fs_blood>-%key
                        %is_draft = <fs_blood>-%is_draft
                        patiennm = ls_blood-full_name
                        age = ls_blood-zage
                        consultant = ls_blood-adm_under
                        zdate = sysdate_local
                        ztime = systime_local
                        %control = VALUE #(
                           patiennm  = if_abap_behv=>mk-on
                           age          = if_abap_behv=>mk-on
                           zdate = if_abap_behv=>mk-on
                           ztime = if_abap_behv=>mk-on
                           patienid = if_abap_behv=>mk-on
                           consultant = if_abap_behv=>mk-on ) ) ) .

      ENDIF.
    ENDLOOP.

  ENDMETHOD.

  METHOD print_form.
    TYPES : BEGIN OF st_xml,
              p_name          TYPE zpatient_name,
              uhid_no         TYPE zpatient_id,
              con_name        TYPE zdoctorname,
              p_age           TYPE zage,
              Date            TYPE zdate,
              Time            TYPE ztime,
              Date2           TYPE zdate,
              b_group         TYPE zblood_group,
              component       TYPE zde_char50,
              num_unit        TYPE zde_char20,
              unit_serial     TYPE zde_char20,
              expirydate      TYPE zdate,
              ordrev1st       TYPE zde_yesno,
              ordrev2nd       TYPE zde_yesno,
              con_sign_1st    TYPE zde_yesno,
              con_sign_2nd    TYPE zde_yesno,
              pat_iden_1st    TYPE zde_yesno,
              pat_iden_2nd    TYPE zde_yesno,
              BLD_COM_1st     TYPE zde_yesno,
              bld_com_2nd     TYPE zde_yesno,
              abo_1st         TYPE zde_yesno,
              abo_2nd         TYPE zde_yesno,
              P_SYMP_1st      TYPE zde_yesno,
              p_symp_2nd      TYPE zde_yesno,
              premedtext      TYPE zde_char100,
              pre_med         TYPE zde_yesno,
              baseline        TYPE zde_yesno,
              base_r          TYPE zde_char25,
              base_b          TYPE zde_char10,
              base_rr         TYPE zde_char10,
              base_tem        TYPE zde_char10,
              base_p          TYPE zde_char10,
              base_t          TYPE ztime,
              min5_r          TYPE zde_char25,
              min5_b          TYPE zde_char10,
              min5_rr         TYPE zde_char10,
              min5_tem        TYPE zde_char10,
              min5_p          TYPE zde_char10,
              min5_t          TYPE ztime,
              min10_r         TYPE zde_char25,
              min10_b         TYPE zde_char10,
              min10_rr        TYPE zde_char10,
              min10_tem       TYPE zde_char10,
              min10_p         TYPE zde_char10,
              min10_t         TYPE ztime,
              min60_r         TYPE zde_char25,
              min60_b         TYPE zde_char10,
              min60_rr        TYPE zde_char10,
              min60_tem       TYPE zde_char10,
              min60_p         TYPE zde_char10,
              min60_t         TYPE ztime,
              min45_r         TYPE zde_char25,
              min45_b         TYPE zde_char10,
              min45_rr        TYPE zde_char10,
              min45_tem       TYPE zde_char10,
              min45_p         TYPE zde_char10,
              min45_t         TYPE ztime,
              min30_r         TYPE zde_char25,
              min30_b         TYPE zde_char10,
              min30_rr        TYPE zde_char10,
              min30_tem       TYPE zde_char10,
              min30_p         TYPE zde_char10,
              min30_t         TYPE ztime,
              min15_r         TYPE zde_char25,
              min15_b         TYPE zde_char10,
              min15_rr        TYPE zde_char10,
              min15_tem       TYPE zde_char10,
              min15_p         TYPE zde_char10,
              min15_t         TYPE ztime,
              min90_r         TYPE zde_char25,
              min90_b         TYPE zde_char10,
              min90_rr        TYPE zde_char10,
              min90_tem       TYPE zde_char10,
              min90_p         TYPE zde_char10,
              min90_t         TYPE ztime,
              min120_r        TYPE zde_char25,
              min120_b        TYPE zde_char10,
              min120_rr       TYPE zde_char10,
              min120_tem      TYPE zde_char10,
              min120_p        TYPE zde_char10,
              min120_t        TYPE ztime,
              min180_r        TYPE zde_char25,
              min180_b        TYPE zde_char10,
              min180_rr       TYPE zde_char10,
              min180_tem      TYPE zde_char10,
              min180_p        TYPE zde_char10,
              min180_t        TYPE ztime,
              min240_r        TYPE zde_char25,
              min240_b        TYPE zde_char10,
              min240_rr       TYPE zde_char10,
              min240_tem      TYPE zde_char10,
              min240_p        TYPE zde_char10,
              min240_t        TYPE ztime,
*              ANY_TRANS
*              TIME_OF_OCC
              act_taken       TYPE zde_char200,
              trans_stop_date TYPE zdate,
              trans_stop_time TYPE ztime,
              ptv_r           TYPE zde_char25,
              ptv_b           TYPE zde_char10,
              ptv_rr          TYPE zde_char10,
              ptv_tem         TYPE zde_char10,
              ptv_p           TYPE zde_char10,
              ptv_t           TYPE ztime,
              nurse_1         TYPE  zde_char50,
              nurse_2         TYPE  zde_char50,
              nurse_date      TYPE zdate,
*              REW_DOCS type zdocname,
              full_name       TYPE zdocname,
              date3           TYPE zdate,
              time3           TYPE ztime,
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

    DATA: lt_xml TYPE STANDARD TABLE OF st_xml,
          wa_xml TYPE st_xml.

    DATA: rs_form            TYPE ty_form_body,
          rs_template        TYPE ty_template_body,
          http_header_fields TYPE if_web_http_request=>name_value_pairs,
          lv_date_time       TYPE zde_char50.

    TRY.
        DATA(time_zone) = cl_abap_context_info=>get_user_time_zone( ).
      CATCH cx_abap_context_info_error.
        "handle exception
    ENDTRY.

    READ ENTITIES OF zblood_i_product IN LOCAL MODE
    ENTITY blood ALL FIELDS WITH
    CORRESPONDING #( keys ) RESULT DATA(it_blood).

    LOOP AT it_blood ASSIGNING FIELD-SYMBOL(<fs_blood>).

      wa_xml-p_name         = <fs_blood>-patiennm.
      wa_xml-uhid_no       = <fs_blood>-patienid.
      wa_xml-con_name      = <fs_blood>-consultant.
      wa_xml-p_age         = <fs_blood>-age.
      wa_xml-Date          = <fs_blood>-zdate.
      wa_xml-Time          = <fs_blood>-ztime.
      wa_xml-Date2         = <fs_blood>-date2.
      wa_xml-b_group       = <fs_blood>-blgrp.
      wa_xml-component     = <fs_blood>-component.
      wa_xml-num_unit      = <fs_blood>-nmunit.
      wa_xml-unit_serial   = <fs_blood>-blunit.
      wa_xml-expirydate    = <fs_blood>-exdate .

      IF <fs_blood>-phy1strn = 'YES'.
        wa_xml-ordrev1st = 1.
      ELSEIF <fs_blood>-phy2ndrn = 'YES'.
        wa_xml-ordrev2nd = 1.
      ENDIF.

      IF <fs_blood>-con2strn = 'YES'.
        wa_xml-con_sign_1st = 1.
      ELSEIF <fs_blood>-con2ndrn = 'YES'.
        wa_xml-con_sign_2nd = 1.
      ENDIF.

      IF <fs_blood>-patient1strn = 'YES'.
        wa_xml-pat_iden_1st = 1.
      ELSEIF <fs_blood>-patient2ndrn = 'YES'.
        wa_xml-pat_iden_2nd = 1.
      ENDIF.

      IF <fs_blood>-blood1strn = 'YES'.
        wa_xml-BLD_COM_1st = 1.
      ELSEIF <fs_blood>-blood2ndrn = 'YES'.
        wa_xml-bld_com_2nd = 1.
      ENDIF.

      IF <fs_blood>-abo1strn = 'YES'.
        wa_xml-abo_1st = 1.
      ELSEIF <fs_blood>-abo2ndrn = 'YES'.
        wa_xml-abo_2nd = 1.
      ENDIF.

      IF <fs_blood>-padvise1strn = 'YES'.
        wa_xml-P_SYMP_1st = 1.
      ELSEIF <fs_blood>-padvise2ndrn = 'YES'.
        wa_xml-p_symp_2nd = 1.
      ENDIF.

      IF <fs_blood>-admincheck = 'YES'.
        wa_xml-pre_med = 1.
      ENDIF.
      wa_xml-premedtext    = <fs_blood>-adminln.

      IF <fs_blood>-baseline = 'YES'.
        wa_xml-baseline = 1.
      ENDIF.
      wa_xml-min5_r        = <fs_blood>-b5minremark.
      wa_xml-min5_b        = <fs_blood>-b5minblood.
      wa_xml-min5_rr       = <fs_blood>-b5minrate.
      wa_xml-min5_tem      = <fs_blood>-b5mintem.
      wa_xml-min5_p        = <fs_blood>-B5minPulse.
      wa_xml-min5_t        = <fs_blood>-b5mintime.
      wa_xml-min10_r       = <fs_blood>-b10minremark.
      wa_xml-min10_b       = <fs_blood>-b10minblood.
      wa_xml-min10_rr      = <fs_blood>-b10minrate.
      wa_xml-min10_tem     = <fs_blood>-b10mintem.
      wa_xml-min10_p       = <fs_blood>-B10minPulse.
      wa_xml-min10_t       = <fs_blood>-b10mintime.
      wa_xml-min60_r       = <fs_blood>-b60minremark.
      wa_xml-min60_b       = <fs_blood>-b60minblood.
      wa_xml-min60_rr      = <fs_blood>-b60minrate.
      wa_xml-min60_tem     = <fs_blood>-b60mintem.
      wa_xml-min60_p       = <fs_blood>-B60minPulse.
      wa_xml-min60_t       = <fs_blood>-b60mintime.
      wa_xml-min45_r       = <fs_blood>-b45minremark.
      wa_xml-min45_b       = <fs_blood>-b45minblood.
      wa_xml-min45_rr      = <fs_blood>-b45minrate.
      wa_xml-min45_tem     = <fs_blood>-b45mintem.
      wa_xml-min45_p       = <fs_blood>-B45minPulse.
      wa_xml-min45_t       = <fs_blood>-b45mintime.
      wa_xml-min30_r       = <fs_blood>-b30minremark.
      wa_xml-min30_b       = <fs_blood>-b30minblood.
      wa_xml-min30_rr      = <fs_blood>-b30minrate.
      wa_xml-min30_tem     = <fs_blood>-b30mintem.
      wa_xml-min30_p       = <fs_blood>-B30minPulse.
      wa_xml-min30_t       = <fs_blood>-b30mintime.
      wa_xml-min15_r       = <fs_blood>-b15minremark.
      wa_xml-min15_b       = <fs_blood>-b15minblood.
      wa_xml-min15_rr      = <fs_blood>-b15minrate.
      wa_xml-min15_tem     = <fs_blood>-b15mintem.
      wa_xml-min15_p       = <fs_blood>-B15minPulse.
      wa_xml-min15_t       = <fs_blood>-b15mintime.
      wa_xml-min90_r       = <fs_blood>-b90minremark.
      wa_xml-min90_b       = <fs_blood>-b90minblood.
      wa_xml-min90_rr      = <fs_blood>-b90minrate.
      wa_xml-min90_tem     = <fs_blood>-b90mintem.
      wa_xml-min90_p       = <fs_blood>-B90minPulse.
      wa_xml-min90_t       = <fs_blood>-b90mintime.
      wa_xml-min120_r      = <fs_blood>-b120minremark.
      wa_xml-min120_b      = <fs_blood>-b120minblood.
      wa_xml-min120_rr     = <fs_blood>-b120minrate.
      wa_xml-min120_tem    = <fs_blood>-b120mintem.
      wa_xml-min120_p      = <fs_blood>-B120minPulse.
      wa_xml-min120_t      = <fs_blood>-b120mintime.
      wa_xml-min180_r      = <fs_blood>-b180minremark.
      wa_xml-min180_b      = <fs_blood>-b180minblood.
      wa_xml-min180_rr     = <fs_blood>-b180minrate.
      wa_xml-min180_tem    = <fs_blood>-b180mintem.
      wa_xml-min180_p      = <fs_blood>-B180minPulse.
      wa_xml-min180_t      = <fs_blood>-b180mintime.
      wa_xml-min240_r      = <fs_blood>-b240minremark.
      wa_xml-min240_b      = <fs_blood>-b240minblood.
      wa_xml-min240_rr     = <fs_blood>-b240minrate.
      wa_xml-min240_tem    = <fs_blood>-b240mintem.
      wa_xml-min240_p      = <fs_blood>-B240minPulse.
      wa_xml-min240_t       = <fs_blood>-b240mintime.
      wa_xml-act_taken     = <fs_blood>-action.
      wa_xml-trans_stop_date = <fs_blood>-transdate.
      wa_xml-trans_stop_time = <fs_blood>-transtime.
      wa_xml-ptv_r         = <fs_blood>-posttotal.
      wa_xml-ptv_b         = <fs_blood>-postblood.
      wa_xml-ptv_rr        = <fs_blood>-postrate.
      wa_xml-ptv_tem       = <fs_blood>-posttem.
      wa_xml-ptv_p         = <fs_blood>-postpulse.
      wa_xml-ptv_t         = <fs_blood>-posttime.
      wa_xml-nurse_1       = <fs_blood>-nurse1.
      wa_xml-nurse_2       = <fs_blood>-nurse2.
      wa_xml-nurse_date    = <fs_blood>-nursedate.
      wa_xml-full_name     = <fs_blood>-reviewnm.
      wa_xml-date3         = <fs_blood>-reviewdate.
      wa_xml-time3         = <fs_blood>-reviewtime.

      DATA(lo_xml_conv2) = cl_sxml_string_writer=>create( type = if_sxml=>co_xt_xml10 ).
      CALL TRANSFORMATION ztrans_blood_product SOURCE root = wa_xml  RESULT XML lo_xml_conv2.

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
            cl_http_destination_provider=>create_by_url( 'https://adsrestapi-formsprocessing.cfapps.us10.hana.ondemand.com/v1/forms/ZYBLOOD_PRODUCT' ).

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
    cl_http_destination_provider=>create_by_url( 'https://adsrestapi-formsprocessing.cfapps.us10.hana.ondemand.com/v1/forms/ZYBLOOD_PRODUCT/templates/ZYBLOOD_PRODUCT' ).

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

      <fs_blood>-attachment = lv_pdf.
      <fs_blood>-mimetype = 'APPLICATION/PDF'.

      CONCATENATE 'Blood and Blood Product Record' <fs_blood>-patienid  '.PDF' INTO <fs_blood>-filename.

      MODIFY ENTITIES OF zblood_i_product IN LOCAL MODE
      ENTITY blood
      UPDATE FIELDS (  attachment mimetype filename )
      WITH CORRESPONDING #( it_blood )
      REPORTED DATA(report_pdf)
      FAILED DATA(failed_pdf).

*    "Read changed data for action result
      READ ENTITIES OF zblood_i_product IN LOCAL MODE
      ENTITY blood
      ALL FIELDS WITH
      CORRESPONDING #( keys )
      RESULT DATA(dis).

      result = VALUE #( FOR diss IN dis
               ( %tky   = diss-%tky
                 %param = diss ) ).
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

ENDCLASS.
