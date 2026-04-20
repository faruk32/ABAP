CLASS lsc_zhims_i_emr_nrl_treat_sht DEFINITION INHERITING FROM cl_abap_behavior_saver.

  PROTECTED SECTION.

    METHODS save_modified REDEFINITION.

ENDCLASS.

CLASS lsc_zhims_i_emr_nrl_treat_sht IMPLEMENTATION.

  METHOD save_modified.


    "------------------ Start of: LOG Generation | Pritam Chattopadhyay ----------------------------"

    " Declaration of required types and work areas for main table and log table"
    DATA: lt_zemr_nrl_tre_sht TYPE STANDARD TABLE OF zemr_nrl_tre_sht,
          lt_emr_nrltsht_log  TYPE STANDARD TABLE OF zemr_nrltsht_log,
          ls_emr_nrltsht_log  TYPE zemr_nrltsht_log.

    DATA: ztime TYPE tzntstmps.
    DATA: lv_object       TYPE c LENGTH 10 VALUE 'ZNR_NRLTSH', " Number range object - 10 char limit
          lv_interval     TYPE c LENGTH 2   VALUE '1',
          lv_quantity     TYPE n LENGTH 20  VALUE '1',
          lv_year         TYPE n LENGTH 4   VALUE 2025,
          lv_number       TYPE n LENGTH 20,
          lv_ret_quantity TYPE n LENGTH 20.

    DATA lo_get_number TYPE REF TO cl_numberrange_buffer.

    lo_get_number = cl_numberrange_buffer=>get_instance( ).

    "---------------------- CREATE LOGIC ------------------------"
    IF create-zhims_i_emr_nrl_treat_sht IS NOT INITIAL.
      lt_zemr_nrl_tre_sht = CORRESPONDING #( create-zhims_i_emr_nrl_treat_sht
                                             MAPPING
                                             episodeid     = episodeid
                                             patientid     = patientid
                                             refby         = refby
                                             slno          = slno
                                             patname       = patname
                                             age           = age
                                             ageunit       = ageunit
                                             gender        = gender
                                             bedno         = bedno
                                             consdoc       = consdoc
                                             rmodoc        = rmodoc
                                             zdate         = zdate
                                             ztime         = ztime
                                             pronote       = pronote
                                             invsord       = invsord
                                             attachment    = attachment
                                             mimetype      = mimetype
                                             filename      = filename
                                             zcreatedby    = zcreatedby
                                             zcreatedat    = zcreatedat
                                             zchngdby      = zchngdby
                                             zlcllastchanged = zlcllastchanged
                                             zlastchanged  = zlastchanged ).

      TRY.
          lo_get_number->if_numberrange_buffer~number_get_main_memory(
            EXPORTING
              iv_object   = |{ lv_object }|
              iv_interval = lv_interval
              iv_quantity = lv_quantity
            IMPORTING
              ev_number             = lv_number
              ev_returned_quantity  = lv_ret_quantity ).
          SHIFT lv_number LEFT DELETING LEADING '0'.
        CATCH cx_number_ranges INTO DATA(lx_nr_error).
      ENDTRY.

      LOOP AT lt_zemr_nrl_tre_sht INTO DATA(ls_zemr_nrl_tre_sht_create).
        GET TIME STAMP FIELD ztime.
        CLEAR ls_emr_nrltsht_log.
        MOVE-CORRESPONDING ls_zemr_nrl_tre_sht_create TO ls_emr_nrltsht_log.
        ls_emr_nrltsht_log-logid              = lv_number.
        ls_emr_nrltsht_log-zchangedby         = sy-uname.
        ls_emr_nrltsht_log-zchangeat          = ztime.
        ls_emr_nrltsht_log-changing_operation = 'CREATE'.
        APPEND ls_emr_nrltsht_log TO lt_emr_nrltsht_log.
      ENDLOOP.

      IF lt_emr_nrltsht_log IS NOT INITIAL.
        INSERT zemr_nrltsht_log FROM TABLE @lt_emr_nrltsht_log.
      ENDIF.
    ENDIF.

    "---------------------- UPDATE LOGIC ------------------------"
    IF update-zhims_i_emr_nrl_treat_sht IS NOT INITIAL.
      lt_zemr_nrl_tre_sht = CORRESPONDING #( update-zhims_i_emr_nrl_treat_sht
                                             MAPPING
                                             episodeid     = episodeid
                                             patientid     = patientid
                                             refby         = refby
                                             slno          = slno
                                             patname       = patname
                                             age           = age
                                             ageunit       = ageunit
                                             gender        = gender
                                             bedno         = bedno
                                             consdoc       = consdoc
                                             rmodoc        = rmodoc
                                             zdate         = zdate
                                             ztime         = ztime
                                             pronote       = pronote
                                             invsord       = invsord
                                             attachment    = attachment
                                             mimetype      = mimetype
                                             filename      = filename
                                             zcreatedby    = zcreatedby
                                             zcreatedat    = zcreatedat
                                             zchngdby      = zchngdby
                                             zlcllastchanged = zlcllastchanged
                                             zlastchanged  = zlastchanged ).

      TRY.
          lo_get_number->if_numberrange_buffer~number_get_main_memory(
            EXPORTING
              iv_object   = |{ lv_object }|
              iv_interval = lv_interval
              iv_quantity = lv_quantity
            IMPORTING
              ev_number             = lv_number
              ev_returned_quantity  = lv_ret_quantity ).
          SHIFT lv_number LEFT DELETING LEADING '0'.
        CATCH cx_number_ranges INTO DATA(lx_nr_error2).
      ENDTRY.

      LOOP AT lt_zemr_nrl_tre_sht INTO DATA(ls_zemr_nrl_tre_sht_upd).
        GET TIME STAMP FIELD ztime.
        CLEAR ls_emr_nrltsht_log.
        MOVE-CORRESPONDING ls_zemr_nrl_tre_sht_upd TO ls_emr_nrltsht_log.
        ls_emr_nrltsht_log-logid              = lv_number.
        ls_emr_nrltsht_log-zchangedby         = sy-uname.
        ls_emr_nrltsht_log-zchangeat          = ztime.
        ls_emr_nrltsht_log-changing_operation = 'UPDATE'.
        APPEND ls_emr_nrltsht_log TO lt_emr_nrltsht_log.
      ENDLOOP.

      IF lt_emr_nrltsht_log IS NOT INITIAL.
        INSERT zemr_nrltsht_log FROM TABLE @lt_emr_nrltsht_log.
      ENDIF.
    ENDIF.

    "---------------------- DELETE LOGIC ------------------------"
    IF delete-zhims_i_emr_nrl_treat_sht IS NOT INITIAL.
      lt_zemr_nrl_tre_sht = CORRESPONDING #( delete-zhims_i_emr_nrl_treat_sht
                                             MAPPING
                                             episodeid     = episodeid
                                             patientid     = patientid
                                             refby         = refby
                                             slno          = slno
*                                             patname       = patname
*                                             age           = age
*                                             ageunit       = ageunit
*                                             gender        = gender
*                                             bedno         = bedno
*                                             consdoc       = consdoc
*                                             rmodoc        = rmodoc
*                                             zdate         = zdate
*                                             ztime         = ztime
*                                             pronote       = pronote
*                                             invsord       = invsord
*                                             attachment    = attachment
*                                             mimetype      = mimetype
*                                             filename      = filename
*                                             zcreatedby    = zcreatedby
*                                             zcreatedat    = zcreatedat
*                                             zchngdby      = zchngdby
*                                             zlcllastchanged = zlcllastchanged
*                                             zlastchanged  = zlastchanged
                                              ).

      TRY.
          lo_get_number->if_numberrange_buffer~number_get_main_memory(
            EXPORTING
              iv_object   = |{ lv_object }|
              iv_interval = lv_interval
              iv_quantity = lv_quantity
            IMPORTING
              ev_number             = lv_number
              ev_returned_quantity  = lv_ret_quantity ).
          SHIFT lv_number LEFT DELETING LEADING '0'.
        CATCH cx_number_ranges INTO DATA(lx_nr_error3).
      ENDTRY.
      """""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""" Comment for Now
      LOOP AT lt_zemr_nrl_tre_sht INTO DATA(ls_zemr_nrl_tre_sht_del).
        GET TIME STAMP FIELD ztime.
        CLEAR ls_emr_nrltsht_log.
        MOVE-CORRESPONDING ls_zemr_nrl_tre_sht_del TO ls_emr_nrltsht_log.
        ls_emr_nrltsht_log-logid              = lv_number.
        ls_emr_nrltsht_log-zchangedby         = sy-uname.
        ls_emr_nrltsht_log-zchangeat          = ztime.
        ls_emr_nrltsht_log-changing_operation = 'DELETE'.
        APPEND ls_emr_nrltsht_log TO lt_emr_nrltsht_log.
      ENDLOOP.

      IF lt_emr_nrltsht_log IS NOT INITIAL.
        INSERT zemr_nrltsht_log FROM TABLE @lt_emr_nrltsht_log.
      ENDIF.
    ENDIF.
    """"""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""
    "------------------ End of: LOG Generation | Pritam Chattopadhyay ------------------------------"

  ENDMETHOD.

ENDCLASS.

CLASS lhc_zhims_i_emr_nrl_treat_sht DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.
    CONSTANTS: c_min TYPE i VALUE 80000000,
               c_max TYPE i VALUE 89999999.

    METHODS get_instance_authorizations FOR INSTANCE AUTHORIZATION
      IMPORTING keys REQUEST requested_authorizations FOR zhims_i_emr_nrl_treat_sht RESULT result.
    METHODS sys_fields FOR DETERMINE ON MODIFY
      IMPORTING keys FOR zhims_i_emr_nrl_treat_sht~sys_fields.
    METHODS print FOR MODIFY
      IMPORTING keys FOR ACTION zhims_i_emr_nrl_treat_sht~print.
    METHODS get_global_authorizations FOR GLOBAL AUTHORIZATION
      IMPORTING REQUEST requested_authorizations FOR zhims_i_emr_nrl_treat_sht RESULT result.
    METHODS get_instance_features FOR INSTANCE FEATURES
      IMPORTING keys REQUEST requested_features FOR zhims_i_emr_nrl_treat_sht RESULT result.
    METHODS mandatory_field_check FOR VALIDATE ON SAVE
      IMPORTING keys FOR zhims_i_emr_nrl_treat_sht~mandatory_field_check.
    METHODS fetchpat FOR DETERMINE ON MODIFY
      IMPORTING keys FOR zhims_i_emr_nrl_treat_sht~fetchpat.
    METHODS cumulative_print FOR MODIFY
      IMPORTING keys FOR ACTION zhims_i_emr_nrl_treat_sht~cumulative_print.
    METHODS earlynumbering_create FOR NUMBERING
      IMPORTING entities FOR CREATE zhims_i_emr_nrl_treat_sht.
*    METHODS PRINT FOR DETERMINE ON SAVE
*      IMPORTING KEYS FOR ZHIMS_I_EMR_NRL_TREAT_SHT~PRINT.

    DATA: mv_use_dest_srv TYPE abap_boolean.
    METHODS:

      __json2abap
        IMPORTING
          ir_input_data TYPE data
        CHANGING
          cr_abap_data  TYPE data.

ENDCLASS.

CLASS lhc_zhims_i_emr_nrl_treat_sht IMPLEMENTATION.

  METHOD get_instance_authorizations.

  ENDMETHOD.

  METHOD sys_fields.

    DATA: mapped_resp   TYPE RESPONSE FOR MAPPED zhims_i_emr_nrl_treat_sht,
          failed_resp   TYPE RESPONSE FOR FAILED zhims_i_emr_nrl_treat_sht,
          reported_resp TYPE RESPONSE FOR REPORTED zhims_i_emr_nrl_treat_sht.

    DATA(sys_date) = cl_abap_context_info=>get_system_date( ).
    TRY.
        DATA(time_zone) = cl_abap_context_info=>get_user_time_zone( ).
      CATCH cx_abap_context_info_error.
        "handle exception
    ENDTRY.
    GET TIME STAMP FIELD DATA(systime).
    CONVERT TIME STAMP systime TIME ZONE time_zone INTO TIME DATA(systime_local).
    CONVERT TIME STAMP systime TIME ZONE time_zone INTO DATE DATA(systime_date).


    READ ENTITIES OF zhims_i_emr_nrl_treat_sht IN LOCAL MODE
    ENTITY zhims_i_emr_nrl_treat_sht  ALL FIELDS WITH
     CORRESPONDING #( keys )
    RESULT DATA(int_treat)
     FAILED DATA(int_treat_read_failed).


    MODIFY ENTITIES OF zhims_i_emr_nrl_treat_sht IN LOCAL MODE
   ENTITY zhims_i_emr_nrl_treat_sht

   UPDATE
   FIELDS ( ztime zdate ) WITH
     VALUE #( FOR emr IN int_treat (

                   %key = emr-%key
                   %is_draft = emr-%is_draft
                   patientid = emr-patientid
                   episodeid = emr-episodeid
                   zdate = systime_date
                   ztime = systime_local

                %control = VALUE #(

                   zdate    = if_abap_behv=>mk-on
                   ztime    = if_abap_behv=>mk-on
                  ) ) )

     MAPPED mapped_resp
     FAILED failed_resp
     REPORTED  reported_resp.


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

*  METHOD PRINT.
*
*    TYPES: BEGIN OF TY_XML,
*             PATIENTNAME     TYPE ZEMR_NRL_TRE_SHT-PATNAME,
*             PATIENTID       TYPE ZEMR_NRL_TRE_SHT-PATIENTID,
*             BEDNO           TYPE ZEMR_NRL_TRE_SHT-BEDNO,
*             GENDER          TYPE ZEMR_NRL_TRE_SHT-GENDER,
*             AGE             TYPE ZEMR_NRL_TRE_SHT-AGE,
*             CONSULTANTNAME  TYPE ZEMR_NRL_TRE_SHT-CONSDOC,
*             DATE            TYPE ZEMR_NRL_TRE_SHT-ZDATE,
*             TIME            TYPE ZEMR_NRL_TRE_SHT-ZTIME,
*             PRG_NOTE_TRTMNT TYPE ZEMR_NRL_TRE_SHT-PRONOTE,
*           END OF TY_XML.
*
*    DATA: IT_XML TYPE STANDARD TABLE OF TY_XML,
*          WA_XML TYPE TY_XML.
*
*    TYPES :
*      BEGIN OF TY_SCHEMA_BODY,
*        XSD_SCHEMA  TYPE XSTRING,
*        SCHEMA_NAME TYPE C LENGTH 30,
*        NOTE        TYPE C LENGTH 280,
*      END OF TY_SCHEMA_BODY,
*      BEGIN OF TY_SCHEMA_BODY_IN,
*        XSD_SCHEMA  TYPE STRING,
*        SCHEMA_NAME TYPE C LENGTH 30,
*        NOTE        TYPE C LENGTH 280,
*      END OF TY_SCHEMA_BODY_IN,
*      BEGIN OF TY_TEMPLATE_BODY,
*        XDP_TEMPLATE        TYPE XSTRING,
*        TEMPLATE_NAME       TYPE C LENGTH 30,
*        DESCRIPTION         TYPE C LENGTH 280,
*        NOTE                TYPE C LENGTH 280,
*        LOCALE              TYPE C LENGTH 6,
*        LANGUAGE            TYPE C LENGTH 280,
*        MASTER_LANGUAGE     TYPE C LENGTH 280,
*        BUSINESS_AREA       TYPE C LENGTH 280,
*        BUSINESS_DEPARTMENT TYPE C LENGTH 280,
*      END OF TY_TEMPLATE_BODY,
*      BEGIN OF TY_TEMPLATE_BODY_IN,
*        XDP_TEMPLATE        TYPE STRING,
*        TEMPLATE_NAME       TYPE C LENGTH 30,
*        DESCRIPTION         TYPE C LENGTH 280,
*        NOTE                TYPE C LENGTH 280,
*        LOCALE              TYPE C LENGTH 6,
*        LANGUAGE            TYPE C LENGTH 280,
*        MASTER_LANGUAGE     TYPE C LENGTH 280,
*        BUSINESS_AREA       TYPE C LENGTH 280,
*        BUSINESS_DEPARTMENT TYPE C LENGTH 280,
*      END OF TY_TEMPLATE_BODY_IN,
*      TT_TEMPLATES TYPE STANDARD TABLE OF TY_TEMPLATE_BODY WITH KEY TEMPLATE_NAME,
*      BEGIN OF TY_FORM_BODY,
*        FORM_NAME   TYPE C LENGTH 30,
*        DESCRIPTION TYPE C LENGTH 280,
*        NOTE        TYPE C LENGTH 30,
*      END OF TY_FORM_BODY,
*      TT_FORMS TYPE STANDARD TABLE OF TY_FORM_BODY WITH KEY FORM_NAME,
*      BEGIN OF TY_VERSION_HISTORY,
*        VERSION_OBJECT_ID      TYPE STRING,
*        VERSION_NUMBER         TYPE STRING,
*        IS_LATEST_VERSION      TYPE ABAP_BOOLEAN,
*        LAST_MODIFICATION_DATE TYPE STRING,
*      END OF TY_VERSION_HISTORY,
*      TT_VERSIONS TYPE STANDARD TABLE OF TY_VERSION_HISTORY WITH KEY VERSION_OBJECT_ID.
*
*    DATA: RS_FORM TYPE TY_FORM_BODY.
*    DATA: RS_FORM_RCPT TYPE TY_FORM_BODY.
*    DATA: RS_TEMPLATE TYPE TY_TEMPLATE_BODY.
*    DATA: RS_TEMPLATE_RCPT TYPE TY_TEMPLATE_BODY.
*
*    READ ENTITIES OF ZHIMS_I_EMR_NRL_TREAT_SHT IN LOCAL MODE
*      ENTITY ZHIMS_I_EMR_NRL_TREAT_SHT  ALL FIELDS WITH
*       CORRESPONDING #( KEYS )
*      RESULT DATA(LT_NRM_EMG_TRT_SHT_PDF)
*       FAILED DATA(LT_NRM_EMG_TRT_SHT_PDF_FAILED).
*
*    LOOP AT LT_NRM_EMG_TRT_SHT_PDF ASSIGNING FIELD-SYMBOL(<FS_NRM_EMG_TRT_SHT_PDF>).
*
*      WA_XML-PATIENTNAME     = <FS_NRM_EMG_TRT_SHT_PDF>-PATNAME.
*      WA_XML-PATIENTID       = <FS_NRM_EMG_TRT_SHT_PDF>-PATIENTID.
*      WA_XML-BEDNO           = <FS_NRM_EMG_TRT_SHT_PDF>-BEDNO.
*      WA_XML-GENDER          = <FS_NRM_EMG_TRT_SHT_PDF>-GENDER.
*      WA_XML-AGE             = <FS_NRM_EMG_TRT_SHT_PDF>-AGE.
*      WA_XML-CONSULTANTNAME  = <FS_NRM_EMG_TRT_SHT_PDF>-CONSDOC.
*      WA_XML-DATE            = <FS_NRM_EMG_TRT_SHT_PDF>-ZDATE.
*      WA_XML-TIME            = <FS_NRM_EMG_TRT_SHT_PDF>-ZTIME.
*      WA_XML-PRG_NOTE_TRTMNT = <FS_NRM_EMG_TRT_SHT_PDF>-PRONOTE.
*
*    ENDLOOP.
*
*    DATA: LS_COOKIES TYPE IF_WEB_HTTP_REQUEST=>COOKIES .
*    DATA: BASE64ENCODER TYPE REF TO CL_WEB_HTTP_UTILITY.
*    DATA(DEMO_MODE) = ABAP_FALSE.
*
*    DATA HTTP_HEADER_FIELDS  TYPE IF_WEB_HTTP_REQUEST=>NAME_VALUE_PAIRS  .
*    DATA TPUSER TYPE STRING.
*    DATA TPPASSWORD TYPE STRING.
*
*    HTTP_HEADER_FIELDS = VALUE #( ( NAME = 'token_type' VALUE = 'bearer' )
*                                  ( NAME = 'x-csrf-token' VALUE = 'fetch' )
*                                  ).
*
*    DATA: LO_XML_CONV TYPE REF TO CL_SXML_STRING_WRITER.
*
*    LO_XML_CONV = CL_SXML_STRING_WRITER=>CREATE( TYPE = IF_SXML=>CO_XT_XML10 ).
*
*    CALL TRANSFORMATION ZYEMR_NRL_TREAT_SHEET SOURCE ROOT = WA_XML  RESULT XML LO_XML_CONV.
*
*    TRY.
*        "create http destination by url; API endpoint for API sandbox
*        DATA(LO_HTTP_DESTINATION) =
*             CL_HTTP_DESTINATION_PROVIDER=>CREATE_BY_URL( 'https://sap-cloud-sp42aw1w.authentication.us10.hana.ondemand.com/oauth/token?grant_type=client_credentials' ).
*
*        DATA(LO_WEB_HTTP_CLIENT) = CL_WEB_HTTP_CLIENT_MANAGER=>CREATE_BY_HTTP_DESTINATION( LO_HTTP_DESTINATION ) .
*
*        "adding headers
*        DATA(LO_WEB_HTTP_REQUEST) = LO_WEB_HTTP_CLIENT->GET_HTTP_REQUEST( ).
*        LO_WEB_HTTP_REQUEST->SET_HEADER_FIELDS( VALUE #(
*        (  NAME = 'Authorization' VALUE = 'basic' )
**        (  NAME = 'DataServiceVersion' VALUE = '2.0' )
*        (  NAME = 'Accept' VALUE = 'application/json' )
*        (  NAME = 'token_type' VALUE = 'bearer' )
*         ) ).
*
*
*        " GET CSRF token
**        LO_WEB_HTTP_CLIENT->GET_HTTP_REQUEST( )->SET_URI_PATH( I_URI_PATH = RELATIVE_URL ).
*        LO_WEB_HTTP_CLIENT->GET_HTTP_REQUEST( )->SET_AUTHORIZATION_BASIC( I_USERNAME = 'sb-b924b7f4-d854-4c1d-b702-76fa16f90314!b303703|ads-xsappname!b65488'
*        I_PASSWORD = '067e266a-f22d-406e-966d-d68bff442dc7$e52Zq91IbnUxtS9FfyHGWrGp1Ma1gpL9fjvR5Co_7o8=' ).
*        LO_WEB_HTTP_CLIENT->GET_HTTP_REQUEST( )->SET_HEADER_FIELDS( HTTP_HEADER_FIELDS ).
*
*
*        DATA(HTTP_RESPONSE) = LO_WEB_HTTP_CLIENT->EXECUTE( IF_WEB_HTTP_CLIENT=>POST ).  "--> works
*        DATA(HTTP_STATUS_CODE) = HTTP_RESPONSE->GET_STATUS( ).
*        DATA(X_CSRF_TOKEN) =  HTTP_RESPONSE->GET_HEADER_FIELD( 'x-csrf-token' ).
*
*
*        DATA(COOKIES) = HTTP_RESPONSE->GET_COOKIES(  ).
*        DATA(HTTP_RESPONSE_BODY) =  HTTP_RESPONSE->GET_TEXT( ).
*
*        HTTP_HEADER_FIELDS = VALUE #( ( NAME = IF_WEB_HTTP_HEADER=>ACCEPT VALUE = |application/json| )
*                              ( NAME = 'x-csrf-token' VALUE =  X_CSRF_TOKEN )
*                              ).
*        LOOP AT COOKIES ASSIGNING FIELD-SYMBOL(<FS_COOKIES_IPD>).
*          LO_WEB_HTTP_CLIENT->GET_HTTP_REQUEST(  )->SET_COOKIE( I_NAME = <FS_COOKIES_IPD>-NAME I_PATH = <FS_COOKIES_IPD>-PATH I_VALUE = <FS_COOKIES_IPD>-VALUE
*                                                         I_DOMAIN = <FS_COOKIES_IPD>-DOMAIN I_EXPIRES = <FS_COOKIES_IPD>-EXPIRES I_SECURE = <FS_COOKIES_IPD>-SECURE ).
*        ENDLOOP.
*        LO_WEB_HTTP_CLIENT->GET_HTTP_REQUEST( )->SET_HEADER_FIELDS( HTTP_HEADER_FIELDS ).
*
*        "set request method and execute request
*        DATA(LO_WEB_HTTP_RESPONSE) = LO_WEB_HTTP_CLIENT->EXECUTE( IF_WEB_HTTP_CLIENT=>GET ).
*        DATA(BEARER) = LO_WEB_HTTP_RESPONSE->GET_HEADER_FIELD( 'access_token' ).
*        DATA(LV_RESPONSE) = LO_WEB_HTTP_RESPONSE->GET_TEXT( ).
*        DATA(LV_HEADER) = LO_WEB_HTTP_RESPONSE->GET_HEADER_FIELD( I_NAME = 'access_token' ).
*
*      CATCH CX_HTTP_DEST_PROVIDER_ERROR CX_WEB_HTTP_CLIENT_ERROR CX_WEB_MESSAGE_ERROR.
*        "error handling
*    ENDTRY.
*
*    SPLIT LV_RESPONSE AT ',' INTO TABLE DATA(ITAB).
*
*    LOOP AT ITAB INTO DATA(LS_TAB).
*
*      IF SY-TABIX EQ 1.
*        SHIFT LS_TAB BY 17 PLACES LEFT.     "Deleting {"access_token":"
**        SHIFT LS_TAB by 1 places RIGHT.
*        DATA(W_LEN) = STRLEN( LS_TAB ).
*        W_LEN = W_LEN - 1.
**        subtract 1 from W_LEN.
*        DATA(LV_TOKEN) = LS_TAB+0(W_LEN).
**        DATA(Bearer_token) = 'Bearer' <token>
*        CONCATENATE 'Bearer' LV_TOKEN INTO DATA(BEARER_TOKEN) SEPARATED BY SPACE.
*
*      ENDIF.
*
*    ENDLOOP.
*
*
***********************************************************************
**                           Call Adobe Form
***********************************************************************
*
*    TRY.
*        "create http destination by url; API endpoint for API sandbox
*        DATA(LO_HTTP_DESTINATION2) =
*             CL_HTTP_DESTINATION_PROVIDER=>CREATE_BY_URL( 'https://adsrestapi-formsprocessing.cfapps.us10.hana.ondemand.com/v1/forms/ZYEMR_NRL_TREAT_SHEET' ).
*
*        "create HTTP client by destination
*        DATA(LO_WEB_HTTP_CLIENT2) = CL_WEB_HTTP_CLIENT_MANAGER=>CREATE_BY_HTTP_DESTINATION( LO_HTTP_DESTINATION2 ) .
*
*        "adding headers
*        DATA(LO_WEB_HTTP_REQUEST2) = LO_WEB_HTTP_CLIENT2->GET_HTTP_REQUEST( ).
*        LO_WEB_HTTP_REQUEST2->SET_HEADER_FIELDS( VALUE #(
*        (  NAME = IF_WEB_HTTP_HEADER=>AUTHORIZATION VALUE = BEARER_TOKEN )
*        (  NAME = 'TPUSER' VALUE = 'sb-b924b7f4-d854-4c1d-b702-76fa16f90314!b303703|ads-xsappname!b65488' )
*        (  NAME = 'TPPASSWORD' VALUE = '067e266a-f22d-406e-966d-d68bff442dc7$e52Zq91IbnUxtS9FfyHGWrGp1Ma1gpL9fjvR5Co_7o8=' )
*        (  NAME = 'DataServiceVersion' VALUE = '2.0' )
*        (  NAME = IF_WEB_HTTP_HEADER=>ACCEPT VALUE = 'application/json' )
*         ) ).
*
*        "set request method and execute request
*        TRY.
*            DATA(LO_WEB_HTTP_RESPONSE2) = LO_WEB_HTTP_CLIENT2->EXECUTE( IF_WEB_HTTP_CLIENT=>GET ).
*          CATCH CX_WEB_HTTP_CLIENT_ERROR.
*            "handle exception
*        ENDTRY.
*        DATA(LV_RESPONSE2) = LO_WEB_HTTP_RESPONSE2->GET_TEXT( ).
*
*
*        DATA LR_DATA TYPE REF TO DATA.
*        LR_DATA = /UI2/CL_JSON=>GENERATE(
*          JSON = LV_RESPONSE2
*          PRETTY_NAME = /UI2/CL_JSON=>PRETTY_MODE-CAMEL_CASE
*        ).
*        IF LR_DATA IS BOUND.
*          ASSIGN LR_DATA->* TO FIELD-SYMBOL(<DATA>).
*          __JSON2ABAP(
*            EXPORTING
*              IR_INPUT_DATA = <DATA>
*            CHANGING
*              CR_ABAP_DATA = RS_FORM
*          ).
*
*        ENDIF.
*      CATCH CX_HTTP_DEST_PROVIDER_ERROR CX_WEB_HTTP_CLIENT_ERROR CX_WEB_MESSAGE_ERROR.
*
*    ENDTRY.
*
*    TRY.
*        "create http destination by url; API endpoint for API sandbox
*        DATA(LO_HTTP_DESTINATION3) =
*             CL_HTTP_DESTINATION_PROVIDER=>CREATE_BY_URL( 'https://adsrestapi-formsprocessing.cfapps.us10.hana.ondemand.com/v1/forms/ZYEMR_NRL_TREAT_SHEET/templates/ZYEMR_NRL_TREAT_SHEET' ).
*
*        "create HTTP client by destination
*        DATA(LO_WEB_HTTP_CLIENT3) = CL_WEB_HTTP_CLIENT_MANAGER=>CREATE_BY_HTTP_DESTINATION( LO_HTTP_DESTINATION3 ) .
*
*        "adding headers
*        DATA(LO_WEB_HTTP_REQUEST3) = LO_WEB_HTTP_CLIENT3->GET_HTTP_REQUEST( ).
*        LO_WEB_HTTP_REQUEST3->SET_HEADER_FIELDS( VALUE #(
*        (  NAME = 'Authorization' VALUE = BEARER_TOKEN )
*        (  NAME = 'TPUSER' VALUE = 'sb-b924b7f4-d854-4c1d-b702-76fa16f90314!b303703|ads-xsappname!b65488' )
*        (  NAME = 'TPPASSWORD' VALUE = '067e266a-f22d-406e-966d-d68bff442dc7$e52Zq91IbnUxtS9FfyHGWrGp1Ma1gpL9fjvR5Co_7o8=' )
*        (  NAME = 'DataServiceVersion' VALUE = '2.0' )
*        (  NAME = 'Accept' VALUE = 'application/json' )
*        (  NAME = 'Content-Type' VALUE = 'application/json' )
*         ) ).
*
*        TRY.
*            LO_WEB_HTTP_REQUEST3->SET_TEXT( '{"changeNotAllowed":false,"embedFont":0,"formLocale":"en_US","printQueue":"PRINT_QUEUE","formType":"print","printNotAllowed":false,"taggedPdf":1,"xdpTemplate":"ZYEMR_NRL_TREAT_SHEET/ZYEMR_NRL_TREAT_SHEET"}' )
  ".
*          CATCH  CX_WEB_MESSAGE_ERROR   INTO DATA(LX_MSG_ERROR).
*
*        ENDTRY.
*        "set request method and execute request
*        TRY.
*            DATA(LO_WEB_HTTP_RESPONSE3) = LO_WEB_HTTP_CLIENT3->EXECUTE( IF_WEB_HTTP_CLIENT=>GET ).
*          CATCH CX_WEB_HTTP_CLIENT_ERROR  INTO DATA(LX_HTTPCLNT).
*
*        ENDTRY.
*        DATA(LV_RESPONSE3) = LO_WEB_HTTP_RESPONSE3->GET_TEXT( ).
**        data(lv_xml) = cl_web_http_utility=>encode_base64( LO_WEB_HTTP_RESPONSE3 )
*
*      CATCH CX_HTTP_DEST_PROVIDER_ERROR CX_WEB_HTTP_CLIENT_ERROR CX_WEB_MESSAGE_ERROR.
*        "error handling
*    ENDTRY.
*
*
*    DATA LR_DATA2 TYPE REF TO DATA.
*    LR_DATA2 = /UI2/CL_JSON=>GENERATE(
*  JSON = LV_RESPONSE3
*  PRETTY_NAME = /UI2/CL_JSON=>PRETTY_MODE-CAMEL_CASE
*).
*    IF LR_DATA2 IS BOUND.
*      ASSIGN LR_DATA2->* TO FIELD-SYMBOL(<DATA2_OPD>).
*      __JSON2ABAP(
*          EXPORTING
*            IR_INPUT_DATA = <DATA2_OPD>
*          CHANGING
*            CR_ABAP_DATA = RS_TEMPLATE
*      ).
*    ENDIF.
*
***********************************************************************
*
***********************************************************************
*    DATA(LS_OUTPUT) = LO_XML_CONV->GET_OUTPUT(  ).
*    TRY.
*        CL_FP_ADS_UTIL=>RENDER_4_PQ(
*          EXPORTING
*            IV_LOCALE       = 'en_US'
*            IV_PQ_NAME      = 'PRINT_QUEUE'
*            IV_XML_DATA     = LS_OUTPUT
*            IV_XDP_LAYOUT   = RS_TEMPLATE-XDP_TEMPLATE
*            IS_OPTIONS      = VALUE #(
*              TRACE_LEVEL = 2 "Use 0 in production environment
*            )
*          IMPORTING
*            EV_TRACE_STRING = DATA(LV_TRACE)
*            EV_PDL          = DATA(LV_PDF)
*        ).
*
*      CATCH CX_FP_ADS_UTIL.
*        "handle exception
*    ENDTRY.
*
*    <FS_NRM_EMG_TRT_SHT_PDF>-ATTACHMENT = LV_PDF.
*    <FS_NRM_EMG_TRT_SHT_PDF>-MIMETYPE = 'APPLICATION/PDF'.
*
*    CONCATENATE <FS_NRM_EMG_TRT_SHT_PDF>-EPISODEID '.PDF' INTO <FS_NRM_EMG_TRT_SHT_PDF>-FILENAME.
*
*    MODIFY ENTITIES OF ZHIMS_I_EMR_NRL_TREAT_SHT IN LOCAL MODE
*    ENTITY ZHIMS_I_EMR_NRL_TREAT_SHT
*    UPDATE FIELDS ( ATTACHMENT MIMETYPE FILENAME )
*    WITH CORRESPONDING #( LT_NRM_EMG_TRT_SHT_PDF )
*    REPORTED DATA(REPORT_PDF)
*    FAILED DATA(FAILED_PDF).
*
*  ENDMETHOD.

  METHOD print.

*    TYPES: BEGIN OF st_note,
*             zdate           TYPE zemr_nrl_tre_sht-zdate,
*             prg_note_trtmnt TYPE string,
*             invsord         TYPE string,
*           END OF st_note.
*    DATA: lt_note TYPE TABLE OF st_note.

    TYPES: BEGIN OF ty_xml,
             patientname     TYPE zemr_nrl_tre_sht-patname,
             patientid       TYPE zemr_nrl_tre_sht-patientid,
             bedno           TYPE zemr_nrl_tre_sht-bedno,
             gender          TYPE zemr_nrl_tre_sht-gender,
             age             TYPE c LENGTH 40,
             consultantname  TYPE zemr_nrl_tre_sht-consdoc,
             date            TYPE zemr_nrl_tre_sht-zdate,
             time            TYPE zemr_nrl_tre_sht-ztime,
             prg_note_trtmnt TYPE zemr_nrl_tre_sht-pronote,
             invsord         TYPE zemr_nrl_tre_sht-invsord,
             rmodoc          TYPE zemr_nrl_tre_sht-rmodoc,
             docid           TYPE c LENGTH 10,
*             prg_note       TYPE STANDARD TABLE OF st_note WITH EMPTY KEY,
           END OF ty_xml.

    DATA: it_xml TYPE STANDARD TABLE OF ty_xml,
          wa_xml TYPE ty_xml.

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

    READ ENTITIES OF zhims_i_emr_nrl_treat_sht IN LOCAL MODE
    ENTITY zhims_i_emr_nrl_treat_sht  ALL FIELDS WITH
    CORRESPONDING #( keys )
    RESULT DATA(lt_nrm_emg_trt_sht_pdf)
    FAILED DATA(lt_nrm_emg_trt_sht_pdf_failed).



    LOOP AT lt_nrm_emg_trt_sht_pdf ASSIGNING FIELD-SYMBOL(<fs_nrm_emg_trt_sht_pdf>).

      SELECT SINGLE * FROM zpatient_reg
       WHERE customerid EQ @<fs_nrm_emg_trt_sht_pdf>-patientid
       INTO  @DATA(wa_pat_reg).

      CONCATENATE wa_pat_reg-ztitle wa_pat_reg-zfname wa_pat_reg-zmname wa_pat_reg-zlname INTO wa_xml-patientname SEPARATED BY space.
      wa_xml-patientid       = <fs_nrm_emg_trt_sht_pdf>-patientid.
**      wa_xml-bedno           = <fs_nrm_emg_trt_sht_pdf>-bedno.
*
*      SELECT SINGLE currentbed1 FROM zmis_bed_allocation_c WHERE admid = @<fs_nrm_emg_trt_sht_pdf>-episodeid
*      INTO @DATA(lv_bed).
*      SELECT SINGLE alloc_bed FROM zipd_adm
*      WHERE adm_id = @<fs_nrm_emg_trt_sht_pdf>-episodeid
*      INTO @DATA(lv_adm_bed).
*
*      DATA lv_currbed TYPE zalloc_bed.
*      IF lv_bed IS NOT INITIAL.
*        lv_currbed = lv_bed.
*      ELSE.
*        lv_currbed = lv_adm_bed.
*      ENDIF.

      wa_xml-bedno           = <fs_nrm_emg_trt_sht_pdf>-bedno.
      wa_xml-gender          = <fs_nrm_emg_trt_sht_pdf>-gender.
      DATA(obj_class) = NEW zdate_to_age(  ).

      obj_class->date_to_age( EXPORTING i_from_date = wa_pat_reg-zdob i_to_date = sys_date IMPORTING e_age_years = e_years e_age_months = e_months e_age_days = e_days ).

      e_year = e_years.
      e_month = e_months.
      e_day = e_days.

      IF wa_pat_reg-zdob IS INITIAL.
        SHIFT wa_pat_reg-zage LEFT DELETING LEADING '0'.
        CONCATENATE wa_pat_reg-zage wa_pat_reg-zage_unit INTO wa_xml-age SEPARATED BY space.
      ELSE.

        IF e_year IS INITIAL OR e_month IS INITIAL.
          CONCATENATE e_day 'Days' INTO wa_xml-age SEPARATED BY space.
        ELSEIF e_year IS INITIAL.
          CONCATENATE e_month 'Months' e_day 'Days' INTO wa_xml-age SEPARATED BY space.
        ELSE.
          CONCATENATE e_year 'Years' e_month 'Months' e_day 'Days' INTO wa_xml-age SEPARATED BY space.

        ENDIF.

      ENDIF.

      wa_xml-consultantname  = <fs_nrm_emg_trt_sht_pdf>-consdoc.
      wa_xml-date            = <fs_nrm_emg_trt_sht_pdf>-zdate.
      wa_xml-time            = <fs_nrm_emg_trt_sht_pdf>-ztime.
      wa_xml-prg_note_trtmnt = <fs_nrm_emg_trt_sht_pdf>-pronote.
      wa_xml-rmodoc          = <fs_nrm_emg_trt_sht_pdf>-rmodoc.
      IF <fs_nrm_emg_trt_sht_pdf>-rmodoc IS NOT INITIAL.
        SELECT SINGLE supplier FROM i_supplier WHERE upper( suppliername ) = @<fs_nrm_emg_trt_sht_pdf>-rmodoc INTO @DATA(lv_docid).
        IF sy-subrc = 0.
          wa_xml-docid = lv_docid.
        ENDIF.
      ENDIF.
**********************************************************************
*      SELECT * FROM zemr_nrl_tre_sht WHERE patientid = @<fs_nrm_emg_trt_sht_pdf>-Patientid AND episodeid = @<fs_nrm_emg_trt_sht_pdf>-Episodeid
*      INTO TABLE @DATA(lt_treat).
*      IF lt_treat IS NOT INITIAL.
*
*        lt_note = VALUE #(
*        FOR ls_treat IN lt_treat (
*        zdate = ls_treat-zdate
*        prg_note_trtmnt = ls_treat-pronote
*        invsord = ls_treat-invsord
*        ) ).
*
*      ENDIF.
*
*       MOVE-CORRESPONDING lt_note   TO wa_xml-prg_note.
**********************************************************************
      wa_xml-invsord         = <fs_nrm_emg_trt_sht_pdf>-invsord.

    ENDLOOP.

    DATA: ls_cookies TYPE if_web_http_request=>cookies .
    DATA: base64encoder TYPE REF TO cl_web_http_utility.
    DATA(demo_mode) = abap_false.

    DATA http_header_fields  TYPE if_web_http_request=>name_value_pairs  .
    DATA tpuser TYPE string.
    DATA tppassword TYPE string.

    http_header_fields = VALUE #( ( name = 'token_type' value = 'bearer' )
                                  ( name = 'x-csrf-token' value = 'fetch' )
                                  ).

    DATA: lo_xml_conv TYPE REF TO cl_sxml_string_writer.

    lo_xml_conv = cl_sxml_string_writer=>create( type = if_sxml=>co_xt_xml10 ).

    CALL TRANSFORMATION zyemr_nrl_treat_sheet SOURCE root = wa_xml  RESULT XML lo_xml_conv.

    TRY.
        "create http destination by url; API endpoint for API sandbox
        DATA(lo_http_destination) =
             cl_http_destination_provider=>create_by_url( 'https://sap-cloud-sp42aw1w.authentication.us10.hana.ondemand.com/oauth/token?grant_type=client_credentials' ).

        DATA(lo_web_http_client) = cl_web_http_client_manager=>create_by_http_destination( lo_http_destination ) .

        "adding headers
        DATA(lo_web_http_request) = lo_web_http_client->get_http_request( ).
        lo_web_http_request->set_header_fields( VALUE #(
        (  name = 'Authorization' value = 'basic' )
*        (  NAME = 'DataServiceVersion' VALUE = '2.0' )
        (  name = 'Accept' value = 'application/json' )
        (  name = 'token_type' value = 'bearer' )
         ) ).


        " GET CSRF token
*        LO_WEB_HTTP_CLIENT->GET_HTTP_REQUEST( )->SET_URI_PATH( I_URI_PATH = RELATIVE_URL ).
        lo_web_http_client->get_http_request( )->set_authorization_basic( i_username = 'sb-b924b7f4-d854-4c1d-b702-76fa16f90314!b303703|ads-xsappname!b65488'
        i_password = '067e266a-f22d-406e-966d-d68bff442dc7$e52Zq91IbnUxtS9FfyHGWrGp1Ma1gpL9fjvR5Co_7o8=' ).
        lo_web_http_client->get_http_request( )->set_header_fields( http_header_fields ).


        DATA(http_response) = lo_web_http_client->execute( if_web_http_client=>post ).  "--> works
        DATA(http_status_code) = http_response->get_status( ).
        DATA(x_csrf_token) =  http_response->get_header_field( 'x-csrf-token' ).


        DATA(cookies) = http_response->get_cookies(  ).
        DATA(http_response_body) =  http_response->get_text( ).

        http_header_fields = VALUE #( ( name = if_web_http_header=>accept value = |application/json| )
                              ( name = 'x-csrf-token' value =  x_csrf_token )
                              ).
        LOOP AT cookies ASSIGNING FIELD-SYMBOL(<fs_cookies_ipd>).
          lo_web_http_client->get_http_request(  )->set_cookie( i_name = <fs_cookies_ipd>-name i_path = <fs_cookies_ipd>-path i_value = <fs_cookies_ipd>-value
                                                         i_domain = <fs_cookies_ipd>-domain i_expires = <fs_cookies_ipd>-expires i_secure = <fs_cookies_ipd>-secure ).
        ENDLOOP.
        lo_web_http_client->get_http_request( )->set_header_fields( http_header_fields ).

        "set request method and execute request
        DATA(lo_web_http_response) = lo_web_http_client->execute( if_web_http_client=>get ).
        DATA(bearer) = lo_web_http_response->get_header_field( 'access_token' ).
        DATA(lv_response) = lo_web_http_response->get_text( ).
        DATA(lv_header) = lo_web_http_response->get_header_field( i_name = 'access_token' ).

      CATCH cx_http_dest_provider_error cx_web_http_client_error cx_web_message_error.
        "error handling
    ENDTRY.

    SPLIT lv_response AT ',' INTO TABLE DATA(itab).

    LOOP AT itab INTO DATA(ls_tab).

      IF sy-tabix EQ 1.
        SHIFT ls_tab BY 17 PLACES LEFT.     "Deleting {"access_token":"
*        SHIFT LS_TAB by 1 places RIGHT.
        DATA(w_len) = strlen( ls_tab ).
        w_len = w_len - 1.
*        subtract 1 from W_LEN.
        DATA(lv_token) = ls_tab+0(w_len).
*        DATA(Bearer_token) = 'Bearer' <token>
        CONCATENATE 'Bearer' lv_token INTO DATA(bearer_token) SEPARATED BY space.

      ENDIF.

    ENDLOOP.


**********************************************************************
*                           Call Adobe Form
**********************************************************************

    TRY.
        "create http destination by url; API endpoint for API sandbox
        DATA(lo_http_destination2) =
             cl_http_destination_provider=>create_by_url( 'https://adsrestapi-formsprocessing.cfapps.us10.hana.ondemand.com/v1/forms/ZYEMR_NRL_TREAT_SHEET' ).

        "create HTTP client by destination
        DATA(lo_web_http_client2) = cl_web_http_client_manager=>create_by_http_destination( lo_http_destination2 ) .

        "adding headers
        DATA(lo_web_http_request2) = lo_web_http_client2->get_http_request( ).
        lo_web_http_request2->set_header_fields( VALUE #(
        (  name = if_web_http_header=>authorization value = bearer_token )
        (  name = 'TPUSER' value = 'sb-b924b7f4-d854-4c1d-b702-76fa16f90314!b303703|ads-xsappname!b65488' )
        (  name = 'TPPASSWORD' value = '067e266a-f22d-406e-966d-d68bff442dc7$e52Zq91IbnUxtS9FfyHGWrGp1Ma1gpL9fjvR5Co_7o8=' )
        (  name = 'DataServiceVersion' value = '2.0' )
        (  name = if_web_http_header=>accept value = 'application/json' )
         ) ).

        "set request method and execute request
        TRY.
            DATA(lo_web_http_response2) = lo_web_http_client2->execute( if_web_http_client=>get ).
          CATCH cx_web_http_client_error.
            "handle exception
        ENDTRY.
        DATA(lv_response2) = lo_web_http_response2->get_text( ).


        DATA lr_data TYPE REF TO data.
        lr_data = /ui2/cl_json=>generate(
          json = lv_response2
          pretty_name = /ui2/cl_json=>pretty_mode-camel_case
        ).
        IF lr_data IS BOUND.
          ASSIGN lr_data->* TO FIELD-SYMBOL(<data>).
          __json2abap(
            EXPORTING
              ir_input_data = <data>
            CHANGING
              cr_abap_data = rs_form
          ).

        ENDIF.
      CATCH cx_http_dest_provider_error cx_web_http_client_error cx_web_message_error.

    ENDTRY.

    TRY.
        "create http destination by url; API endpoint for API sandbox
        DATA(lo_http_destination3) =
             cl_http_destination_provider=>create_by_url( 'https://adsrestapi-formsprocessing.cfapps.us10.hana.ondemand.com/v1/forms/ZYEMR_NRL_TREAT_SHEET/templates/ZYEMR_NRL_TREAT_SHEET' ).

        "create HTTP client by destination
        DATA(lo_web_http_client3) = cl_web_http_client_manager=>create_by_http_destination( lo_http_destination3 ) .

        "adding headers
        DATA(lo_web_http_request3) = lo_web_http_client3->get_http_request( ).
        lo_web_http_request3->set_header_fields( VALUE #(
        (  name = 'Authorization' value = bearer_token )
        (  name = 'TPUSER' value = 'sb-b924b7f4-d854-4c1d-b702-76fa16f90314!b303703|ads-xsappname!b65488' )
        (  name = 'TPPASSWORD' value = '067e266a-f22d-406e-966d-d68bff442dc7$e52Zq91IbnUxtS9FfyHGWrGp1Ma1gpL9fjvR5Co_7o8=' )
        (  name = 'DataServiceVersion' value = '2.0' )
        (  name = 'Accept' value = 'application/json' )
        (  name = 'Content-Type' value = 'application/json' )
         ) ).

        TRY.
            lo_web_http_request3->set_text( '{"changeNotAllowed":false,"embedFont":0,"formLocale":"en_US","printQueue":"PRINT_QUEUE","formType":"print","printNotAllowed":false,"taggedPdf":1,"xdpTemplate":"ZYEMR_NRL_TREAT_SHEET/ZYEMR_NRL_TREAT_SHEET"}' ).
          CATCH  cx_web_message_error   INTO DATA(lx_msg_error).

        ENDTRY.
        "set request method and execute request
        TRY.
            DATA(lo_web_http_response3) = lo_web_http_client3->execute( if_web_http_client=>get ).
          CATCH cx_web_http_client_error  INTO DATA(lx_httpclnt).

        ENDTRY.
        DATA(lv_response3) = lo_web_http_response3->get_text( ).
*        data(lv_xml) = cl_web_http_utility=>encode_base64( LO_WEB_HTTP_RESPONSE3 )

      CATCH cx_http_dest_provider_error cx_web_http_client_error cx_web_message_error.
        "error handling
    ENDTRY.


    DATA lr_data2 TYPE REF TO data.
    lr_data2 = /ui2/cl_json=>generate(
  json = lv_response3
  pretty_name = /ui2/cl_json=>pretty_mode-camel_case
).
    IF lr_data2 IS BOUND.
      ASSIGN lr_data2->* TO FIELD-SYMBOL(<data2_opd>).
      __json2abap(
          EXPORTING
            ir_input_data = <data2_opd>
          CHANGING
            cr_abap_data = rs_template
      ).
    ENDIF.

**********************************************************************

**********************************************************************
    DATA(ls_output) = lo_xml_conv->get_output(  ).
    TRY.
        cl_fp_ads_util=>render_pdf(
          EXPORTING
            iv_locale       = 'en_US'
*            IV_PQ_NAME      = 'PRINT_QUEUE'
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

    <fs_nrm_emg_trt_sht_pdf>-attachment = lv_pdf.
    <fs_nrm_emg_trt_sht_pdf>-mimetype = 'APPLICATION/PDF'.

    CONCATENATE <fs_nrm_emg_trt_sht_pdf>-episodeid '.PDF' INTO <fs_nrm_emg_trt_sht_pdf>-filename.

    MODIFY ENTITIES OF zhims_i_emr_nrl_treat_sht IN LOCAL MODE
    ENTITY zhims_i_emr_nrl_treat_sht
    UPDATE FIELDS ( attachment mimetype filename )
    WITH CORRESPONDING #( lt_nrm_emg_trt_sht_pdf )
    REPORTED DATA(report_pdf)
    FAILED DATA(failed_pdf).

  ENDMETHOD.

  METHOD get_global_authorizations.

    TRY.
        DATA(lv_user_bp) = cl_abap_context_info=>get_user_business_partner_id( ).
      CATCH cx_abap_context_info_error.
        "handle exception
    ENDTRY.
    SELECT SINGLE * FROM zauth_admin_tab
    WHERE appname = 'NETS'       "Emergency Treatment Sheet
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


  ENDMETHOD.

  METHOD earlynumbering_create.

    SELECT SINGLE FROM zemr_nrl_tre_sht FIELDS MAX( slno ) INTO @DATA(id_max).
    SELECT SINGLE FROM zemr_ntreat_shdt FIELDS MAX( slno ) INTO @DATA(id_max1).
*    IF id_max IS INITIAL.
*      id_max = c_min.
*    ELSE.
    LOOP AT entities INTO DATA(entity).
      IF id_max IS INITIAL AND id_max1 IS INITIAL.
        id_max = c_min.
      ELSEIF id_max IS INITIAL AND id_max1 IS NOT INITIAL.
        id_max =  id_max1 + 1.
      ELSE.
        IF id_max1 IS NOT INITIAL AND id_max1 GT id_max.
          id_max = id_max1.
          id_max += 1.
        ELSE.
          id_max += 1.
        ENDIF.
      ENDIF.

      entity-slno = id_max.
      APPEND CORRESPONDING #( entity ) TO mapped-zhims_i_emr_nrl_treat_sht.
    ENDLOOP.
  ENDMETHOD.

  METHOD get_instance_features.

    TRY.
        DATA(lv_user_bp) = cl_abap_context_info=>get_user_business_partner_id( ).
      CATCH cx_abap_context_info_error.
        "handle exception
    ENDTRY.
    SELECT SINGLE * FROM zauth_admin_tab
    WHERE appname = 'NETS'       "Emergency Treatment Sheet
    AND userid = @lv_user_bp
    INTO @DATA(ls_auth).


    READ ENTITIES OF zhims_i_emr_nrl_treat_sht IN LOCAL MODE
          ENTITY zhims_i_emr_nrl_treat_sht ALL FIELDS
          WITH CORRESPONDING #( keys )
          RESULT DATA(lt_emr).
    LOOP AT lt_emr INTO DATA(ls_emr).

      SELECT SINGLE * FROM zipd_disward
         WHERE admissionid = @ls_emr-episodeid
         INTO @DATA(ls_disword).
      SELECT SINGLE * FROM zemr_nrl_tre_sht WHERE  episodeid = @ls_emr-episodeid
      AND patientid  = @ls_emr-patientid
      AND refby  = @ls_emr-refby
      AND slno  = @ls_emr-slno
      INTO @DATA(emrdb).
      APPEND VALUE #(

     %tky = ls_emr-%tky

**********************************************************************Added for Field Edit Authorization
    %field-zdate = COND #( WHEN lv_user_bp = '9980000000' OR lv_user_bp = '9980000165' OR lv_user_bp = '9980000307'
    THEN if_abap_behv=>fc-f-unrestricted
    ELSE if_abap_behv=>fc-f-read_only )
    %field-ztime = COND #( WHEN lv_user_bp = '9980000000' OR lv_user_bp = '9980000165' OR lv_user_bp = '9980000307'
    THEN if_abap_behv=>fc-f-unrestricted
    ELSE if_abap_behv=>fc-f-read_only )
**********************************************************************

     %action-edit  = COND #( WHEN ( ls_disword-diswardid IS INITIAL AND ls_auth-updateflag = abap_true )
                                   OR emrdb IS INITIAL
                                THEN if_abap_behv=>fc-o-enabled
                                ELSE if_abap_behv=>fc-o-disabled )
     %update = COND #(  WHEN ( ls_disword-diswardid IS INITIAL AND ls_auth-updateflag = abap_true )
                                   OR emrdb IS INITIAL
                                THEN if_abap_behv=>fc-o-enabled
                                ELSE if_abap_behv=>fc-o-disabled )
     %delete = COND #(  WHEN ( ls_disword-diswardid IS INITIAL AND ls_auth-deleteflag = abap_true )
                                   OR emrdb IS INITIAL
                                THEN if_abap_behv=>fc-o-enabled
                                ELSE if_abap_behv=>fc-o-disabled )

     %action-print  = COND #( WHEN ls_emr-%is_draft = if_abap_behv=>mk-off
                                THEN if_abap_behv=>fc-o-enabled
                                ELSE if_abap_behv=>fc-o-disabled )

               ) TO result.
    ENDLOOP.
  ENDMETHOD.

  METHOD mandatory_field_check.
    DATA permission_request TYPE STRUCTURE FOR PERMISSIONS REQUEST zhims_i_emr_nrl_treat_sht.
    DATA reported_patient LIKE LINE OF reported-zhims_i_emr_nrl_treat_sht.
    DATA(description_permission_request) = CAST cl_abap_structdescr( cl_abap_typedescr=>describe_by_data_ref( REF #( permission_request-%field ) ) ).
    DATA(components_permission_request) = description_permission_request->get_components(  ).

    LOOP AT components_permission_request INTO DATA(component_permission_request).
      permission_request-%field-(component_permission_request-name) = if_abap_behv=>mk-on.
    ENDLOOP.

    " Get current field values
    READ ENTITIES OF zhims_i_emr_nrl_treat_sht IN LOCAL MODE
    ENTITY zhims_i_emr_nrl_treat_sht
    ALL FIELDS
    WITH CORRESPONDING #( keys )
    RESULT DATA(entities).

    LOOP AT entities INTO DATA(entity).

      GET PERMISSIONS ONLY INSTANCE FEATURES ENTITY zhims_i_emr_nrl_treat_sht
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

          APPEND VALUE #( %tky = entity-%tky ) TO failed-zhims_i_emr_nrl_treat_sht.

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

          APPEND reported_patient  TO reported-zhims_i_emr_nrl_treat_sht.

        ENDIF.
      ENDLOOP.

    ENDLOOP.
  ENDMETHOD.

  METHOD fetchpat.

    DATA: fullname   TYPE c LENGTH 82,
          presentbed TYPE zhims_i_emr_nrl_treat_sht-bedno.
    READ ENTITIES OF zhims_i_emr_nrl_treat_sht IN LOCAL MODE
    ENTITY zhims_i_emr_nrl_treat_sht
    ALL FIELDS
    WITH CORRESPONDING #( keys )
    RESULT DATA(it_emr_sht).

    LOOP AT it_emr_sht INTO DATA(ls_emr_sht).

      SELECT SINGLE * FROM zipd_adm
      WHERE patient_id = @ls_emr_sht-patientid
      AND adm_id = @ls_emr_sht-episodeid
      INTO @DATA(ls_adm).

      SELECT SINGLE * FROM zpatient_reg
          WHERE  customerid = @ls_emr_sht-patientid
          INTO @DATA(ls_name1).


      SELECT MAX( sl_no ) FROM zipd_bed_item  WHERE adm_id = @ls_emr_sht-episodeid
                                              AND sl_no NE 3301
                                              AND fromdt LE @ls_emr_sht-zdate
                                              AND todt   GE @ls_emr_sht-zdate
      INTO  @DATA(max_slno).

      IF max_slno IS INITIAL.
        DATA lv_slno TYPE zipd_bed_item-sl_no.
        SELECT MAX( sl_no ) FROM zipd_bed_item  WHERE adm_id = @ls_emr_sht-episodeid
        AND sl_no NE 3301
        INTO  @DATA(max_slno1).
        lv_slno = max_slno1.
      ELSE.
        lv_slno = max_slno.
      ENDIF.
      SELECT SINGLE presentbedid , changablebedid, todt FROM zipd_bed_item WHERE adm_id = @ls_emr_sht-episodeid
                                                                     AND sl_no = @lv_slno
                                                                     AND sl_no NE 3301
                                                                     INTO @DATA(ls_beds).

      IF ls_beds-presentbedid IS NOT INITIAL AND ls_beds-changablebedid IS NOT INITIAL AND max_slno IS NOT INITIAL AND ls_beds-todt = ls_emr_sht-zdate.
        presentbed = ls_beds-changablebedid.
      ELSEIF ls_beds-presentbedid IS NOT INITIAL AND ls_beds-changablebedid IS NOT INITIAL AND max_slno IS NOT INITIAL AND ls_beds-todt NE ls_emr_sht-zdate.
        presentbed = ls_beds-presentbedid.
      ELSEIF ls_beds-presentbedid IS NOT INITIAL AND ls_beds-changablebedid IS NOT INITIAL AND max_slno IS INITIAL.
        presentbed = ls_beds-changablebedid.
      ELSEIF    ls_beds-presentbedid IS NOT INITIAL AND ls_beds-changablebedid IS INITIAL.
        presentbed = ls_beds-presentbedid.
      ELSEIF ls_beds-presentbedid IS INITIAL AND ls_beds-changablebedid IS INITIAL.
        SELECT SINGLE alloc_bed  FROM zipd_adm WHERE adm_id = @ls_emr_sht-episodeid
      INTO @presentbed.
      ENDIF.

      CONCATENATE ls_name1-zfname ls_name1-zmname ls_name1-zlname INTO fullname SEPARATED BY space.

      MODIFY ENTITIES OF zhims_i_emr_nrl_treat_sht IN LOCAL MODE
          ENTITY zhims_i_emr_nrl_treat_sht
          UPDATE FIELDS ( patname age ageunit gender bedno consdoc )
          WITH VALUE #( (
                             %key        = ls_emr_sht-%key
                             %is_draft   = ls_emr_sht-%is_draft
                             patname = fullname
                             age     = ls_name1-zage
                             ageunit = ls_name1-zage_unit
                             gender  = ls_name1-zgender
                             bedno   = presentbed
                             consdoc = ls_adm-adm_under
                            %control = VALUE #(

                             patname   = if_abap_behv=>mk-on
                             age       = if_abap_behv=>mk-on
                             ageunit   = if_abap_behv=>mk-on
                             gender    = if_abap_behv=>mk-on
                             bedno     = if_abap_behv=>mk-on
                             consdoc   = if_abap_behv=>mk-on
                       ) ) ) .

    ENDLOOP.

  ENDMETHOD.

  METHOD cumulative_print.
    TYPES: BEGIN OF st_note,
             date            TYPE string,
             time            TYPE string,
             preparedby      TYPE string,
             prg_note_trtmnt TYPE string,
             invsord         TYPE string,
           END OF st_note.
    DATA: lt_note TYPE TABLE OF st_note.

    TYPES: BEGIN OF ty_xml,
             patientname    TYPE zemr_nrl_tre_sht-patname,
             patientid      TYPE zemr_nrl_tre_sht-patientid,
             bedno          TYPE zemr_nrl_tre_sht-bedno,
             gender         TYPE zemr_nrl_tre_sht-gender,
             age            TYPE c LENGTH 40,
             consultantname TYPE zemr_nrl_tre_sht-consdoc,
             date           TYPE zemr_nrl_tre_sht-zdate,
             time           TYPE zemr_nrl_tre_sht-ztime,
*               prg_note_trtmnt type zemr_nrl_tre_sht-pronote,
*               invsord         type zemr_nrl_tre_sht-invsord,
             rmodoc         TYPE zemr_nrl_tre_sht-rmodoc,
             docid          TYPE c LENGTH 10,
             row1           TYPE STANDARD TABLE OF st_note WITH EMPTY KEY,
           END OF ty_xml.

    DATA: it_xml TYPE STANDARD TABLE OF ty_xml,
          wa_xml TYPE ty_xml.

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

    READ ENTITIES OF zhims_i_emr_nrl_treat_sht IN LOCAL MODE
    ENTITY zhims_i_emr_nrl_treat_sht  ALL FIELDS WITH
    CORRESPONDING #( keys )
    RESULT DATA(lt_nrm_emg_trt_sht_pdf)
    FAILED DATA(lt_nrm_emg_trt_sht_pdf_failed).

    LOOP AT lt_nrm_emg_trt_sht_pdf ASSIGNING FIELD-SYMBOL(<fs_nrm_emg_trt_sht_pdf>).

      SELECT SINGLE * FROM zpatient_reg
       WHERE customerid EQ @<fs_nrm_emg_trt_sht_pdf>-patientid
       INTO  @DATA(wa_pat_reg).

*      wa_xml-patientname     = <fs_nrm_emg_trt_sht_pdf>-patname.
      CONCATENATE wa_pat_reg-ztitle wa_pat_reg-zfname wa_pat_reg-zmname wa_pat_reg-zlname INTO wa_xml-patientname SEPARATED BY space.
      wa_xml-patientid       = <fs_nrm_emg_trt_sht_pdf>-patientid.
*      wa_xml-bedno           = <fs_nrm_emg_trt_sht_pdf>-bedno.

      SELECT SINGLE currentbed1 FROM zmis_bed_allocation_c WHERE admid = @<fs_nrm_emg_trt_sht_pdf>-episodeid
      INTO @DATA(lv_bed).
      SELECT SINGLE * FROM zipd_adm
      WHERE adm_id = @<fs_nrm_emg_trt_sht_pdf>-episodeid
      INTO @DATA(ls_adm).

      DATA lv_currbed TYPE zalloc_bed.
      IF lv_bed IS NOT INITIAL.
        lv_currbed = lv_bed.
      ELSE.
        lv_currbed = ls_adm-alloc_bed.
      ENDIF.

      wa_xml-bedno           = lv_currbed.
      wa_xml-gender          = <fs_nrm_emg_trt_sht_pdf>-gender.
*      wa_xml-age             = <fs_nrm_emg_trt_sht_pdf>-age.

*      SELECT SINGLE zdob, zage
*      FROM zpatient_reg
*      WHERE customerid EQ @<fs_nrm_emg_trt_sht_pdf>-patientid INTO ( @DATA(lv_dob), @<fs_nrm_emg_trt_sht_pdf>-age ).
*      IF sy-subrc = 0.
*        DATA(obj_class) = NEW zdate_to_age( ).
*        obj_class->date_to_age( EXPORTING i_from_date = lv_dob i_to_date = sys_date IMPORTING e_age_years = e_years e_age_months = e_months e_age_days = e_days ).
*        e_year = e_years.
*        e_month = e_months.
*        e_day = e_days.
*        CONCATENATE e_year 'Year(s)' e_month 'Month(s)' e_day 'Day(s)' INTO wa_xml-age SEPARATED BY space.
*      ENDIF.


      DATA(obj_class) = NEW zdate_to_age(  ).

      obj_class->date_to_age( EXPORTING i_from_date = wa_pat_reg-zdob i_to_date = sys_date IMPORTING e_age_years = e_years e_age_months = e_months e_age_days = e_days ).

      e_year = e_years.
      e_month = e_months.
      e_day = e_days.

      IF wa_pat_reg-zdob IS INITIAL.
        SHIFT wa_pat_reg-zage LEFT DELETING LEADING '0'.
        CONCATENATE wa_pat_reg-zage wa_pat_reg-zage_unit INTO wa_xml-age SEPARATED BY space.
      ELSE.

        IF e_year IS INITIAL OR e_month IS INITIAL.
          CONCATENATE e_day 'Days' INTO wa_xml-age SEPARATED BY space.
        ELSEIF e_year IS INITIAL.
          CONCATENATE e_month 'Months' e_day 'Days' INTO wa_xml-age SEPARATED BY space.
        ELSE.
          CONCATENATE e_year 'Years' e_month 'Months' e_day 'Days' INTO wa_xml-age SEPARATED BY space.

        ENDIF.

      ENDIF.

      wa_xml-consultantname  = <fs_nrm_emg_trt_sht_pdf>-consdoc.
*      wa_xml-date            = <fs_nrm_emg_trt_sht_pdf>-zdate.
      wa_xml-date            = ls_adm-eff_date.
      wa_xml-time            = ls_adm-eff_time.
*      wa_xml-prg_note_trtmnt = <fs_nrm_emg_trt_sht_pdf>-pronote.
      wa_xml-rmodoc          = <fs_nrm_emg_trt_sht_pdf>-rmodoc.
      IF <fs_nrm_emg_trt_sht_pdf>-rmodoc IS NOT INITIAL.
        SELECT SINGLE supplier FROM i_supplier WHERE upper( suppliername ) = @<fs_nrm_emg_trt_sht_pdf>-rmodoc INTO @DATA(lv_docid).
        IF sy-subrc = 0.
          wa_xml-docid = lv_docid.
        ENDIF.
      ENDIF.
**********************************************************************
      SELECT * FROM zemr_nrl_tre_sht WHERE patientid = @<fs_nrm_emg_trt_sht_pdf>-patientid AND episodeid = @<fs_nrm_emg_trt_sht_pdf>-episodeid
      INTO TABLE @DATA(lt_treat).
      SORT lt_treat ASCENDING BY zdate ztime.
      IF lt_treat IS NOT INITIAL.

        lt_note = VALUE #(
        FOR ls_treat IN lt_treat (
        date =   ls_treat-zdate
        time =   ls_treat-ztime
        preparedby =  ls_treat-rmodoc
        prg_note_trtmnt = ls_treat-pronote
        invsord = ls_treat-invsord
        ) ).

      ENDIF.


      MOVE-CORRESPONDING lt_note   TO wa_xml-row1.
**********************************************************************
*      wa_xml-invsord         = <fs_nrm_emg_trt_sht_pdf>-invsord.

    ENDLOOP.

    DATA: ls_cookies TYPE if_web_http_request=>cookies .
    DATA: base64encoder TYPE REF TO cl_web_http_utility.
    DATA(demo_mode) = abap_false.

    DATA http_header_fields  TYPE if_web_http_request=>name_value_pairs  .
    DATA tpuser TYPE string.
    DATA tppassword TYPE string.

    http_header_fields = VALUE #( ( name = 'token_type' value = 'bearer' )
                                  ( name = 'x-csrf-token' value = 'fetch' )
                                  ).

    DATA: lo_xml_conv TYPE REF TO cl_sxml_string_writer.

    lo_xml_conv = cl_sxml_string_writer=>create( type = if_sxml=>co_xt_xml10 ).

    CALL TRANSFORMATION zyemr_nrl_treat_sheet_c SOURCE root = wa_xml  RESULT XML lo_xml_conv.

    TRY.
        "create http destination by url; API endpoint for API sandbox
        DATA(lo_http_destination) =
             cl_http_destination_provider=>create_by_url( 'https://sap-cloud-sp42aw1w.authentication.us10.hana.ondemand.com/oauth/token?grant_type=client_credentials' ).

        DATA(lo_web_http_client) = cl_web_http_client_manager=>create_by_http_destination( lo_http_destination ) .

        "adding headers
        DATA(lo_web_http_request) = lo_web_http_client->get_http_request( ).
        lo_web_http_request->set_header_fields( VALUE #(
        (  name = 'Authorization' value = 'basic' )
*        (  NAME = 'DataServiceVersion' VALUE = '2.0' )
        (  name = 'Accept' value = 'application/json' )
        (  name = 'token_type' value = 'bearer' )
         ) ).


        " GET CSRF token
*        LO_WEB_HTTP_CLIENT->GET_HTTP_REQUEST( )->SET_URI_PATH( I_URI_PATH = RELATIVE_URL ).
        lo_web_http_client->get_http_request( )->set_authorization_basic( i_username = 'sb-b924b7f4-d854-4c1d-b702-76fa16f90314!b303703|ads-xsappname!b65488'
        i_password = '067e266a-f22d-406e-966d-d68bff442dc7$e52Zq91IbnUxtS9FfyHGWrGp1Ma1gpL9fjvR5Co_7o8=' ).
        lo_web_http_client->get_http_request( )->set_header_fields( http_header_fields ).


        DATA(http_response) = lo_web_http_client->execute( if_web_http_client=>post ).  "--> works
        DATA(http_status_code) = http_response->get_status( ).
        DATA(x_csrf_token) =  http_response->get_header_field( 'x-csrf-token' ).


        DATA(cookies) = http_response->get_cookies(  ).
        DATA(http_response_body) =  http_response->get_text( ).

        http_header_fields = VALUE #( ( name = if_web_http_header=>accept value = |application/json| )
                              ( name = 'x-csrf-token' value =  x_csrf_token )
                              ).
        LOOP AT cookies ASSIGNING FIELD-SYMBOL(<fs_cookies_ipd>).
          lo_web_http_client->get_http_request(  )->set_cookie( i_name = <fs_cookies_ipd>-name i_path = <fs_cookies_ipd>-path i_value = <fs_cookies_ipd>-value
                                                         i_domain = <fs_cookies_ipd>-domain i_expires = <fs_cookies_ipd>-expires i_secure = <fs_cookies_ipd>-secure ).
        ENDLOOP.
        lo_web_http_client->get_http_request( )->set_header_fields( http_header_fields ).

        "set request method and execute request
        DATA(lo_web_http_response) = lo_web_http_client->execute( if_web_http_client=>get ).
        DATA(bearer) = lo_web_http_response->get_header_field( 'access_token' ).
        DATA(lv_response) = lo_web_http_response->get_text( ).
        DATA(lv_header) = lo_web_http_response->get_header_field( i_name = 'access_token' ).

      CATCH cx_http_dest_provider_error cx_web_http_client_error cx_web_message_error.
        "error handling
    ENDTRY.

    SPLIT lv_response AT ',' INTO TABLE DATA(itab).

    LOOP AT itab INTO DATA(ls_tab).

      IF sy-tabix EQ 1.
        SHIFT ls_tab BY 17 PLACES LEFT.     "Deleting {"access_token":"
*        SHIFT LS_TAB by 1 places RIGHT.
        DATA(w_len) = strlen( ls_tab ).
        w_len = w_len - 1.
*        subtract 1 from W_LEN.
        DATA(lv_token) = ls_tab+0(w_len).
*        DATA(Bearer_token) = 'Bearer' <token>
        CONCATENATE 'Bearer' lv_token INTO DATA(bearer_token) SEPARATED BY space.

      ENDIF.

    ENDLOOP.


**********************************************************************
*                           Call Adobe Form
**********************************************************************

    TRY.
        "create http destination by url; API endpoint for API sandbox
        DATA(lo_http_destination2) =
             cl_http_destination_provider=>create_by_url( 'https://adsrestapi-formsprocessing.cfapps.us10.hana.ondemand.com/v1/forms/ZYEMR_NRL_TREAT_SHEET_C' ).

        "create HTTP client by destination
        DATA(lo_web_http_client2) = cl_web_http_client_manager=>create_by_http_destination( lo_http_destination2 ) .

        "adding headers
        DATA(lo_web_http_request2) = lo_web_http_client2->get_http_request( ).
        lo_web_http_request2->set_header_fields( VALUE #(
        (  name = if_web_http_header=>authorization value = bearer_token )
        (  name = 'TPUSER' value = 'sb-b924b7f4-d854-4c1d-b702-76fa16f90314!b303703|ads-xsappname!b65488' )
        (  name = 'TPPASSWORD' value = '067e266a-f22d-406e-966d-d68bff442dc7$e52Zq91IbnUxtS9FfyHGWrGp1Ma1gpL9fjvR5Co_7o8=' )
        (  name = 'DataServiceVersion' value = '2.0' )
        (  name = if_web_http_header=>accept value = 'application/json' )
         ) ).

        "set request method and execute request
        TRY.
            DATA(lo_web_http_response2) = lo_web_http_client2->execute( if_web_http_client=>get ).
          CATCH cx_web_http_client_error.
            "handle exception
        ENDTRY.
        DATA(lv_response2) = lo_web_http_response2->get_text( ).


        DATA lr_data TYPE REF TO data.
        lr_data = /ui2/cl_json=>generate(
          json = lv_response2
          pretty_name = /ui2/cl_json=>pretty_mode-camel_case
        ).
        IF lr_data IS BOUND.
          ASSIGN lr_data->* TO FIELD-SYMBOL(<data>).
          __json2abap(
            EXPORTING
              ir_input_data = <data>
            CHANGING
              cr_abap_data = rs_form
          ).

        ENDIF.
      CATCH cx_http_dest_provider_error cx_web_http_client_error cx_web_message_error.

    ENDTRY.

    TRY.
        "create http destination by url; API endpoint for API sandbox
        DATA(lo_http_destination3) =
             cl_http_destination_provider=>create_by_url( 'https://adsrestapi-formsprocessing.cfapps.us10.hana.ondemand.com/v1/forms/ZYEMR_NRL_TREAT_SHEET_C/templates/ZYEMR_NRL_TREAT_SHEET_C' ).

        "create HTTP client by destination
        DATA(lo_web_http_client3) = cl_web_http_client_manager=>create_by_http_destination( lo_http_destination3 ) .

        "adding headers
        DATA(lo_web_http_request3) = lo_web_http_client3->get_http_request( ).
        lo_web_http_request3->set_header_fields( VALUE #(
        (  name = 'Authorization' value = bearer_token )
        (  name = 'TPUSER' value = 'sb-b924b7f4-d854-4c1d-b702-76fa16f90314!b303703|ads-xsappname!b65488' )
        (  name = 'TPPASSWORD' value = '067e266a-f22d-406e-966d-d68bff442dc7$e52Zq91IbnUxtS9FfyHGWrGp1Ma1gpL9fjvR5Co_7o8=' )
        (  name = 'DataServiceVersion' value = '2.0' )
        (  name = 'Accept' value = 'application/json' )
        (  name = 'Content-Type' value = 'application/json' )
         ) ).

        TRY.
            lo_web_http_request3->set_text(
'{"changeNotAllowed":false,"embedFont":0,"formLocale":"en_US","printQueue":"PRINT_QUEUE","formType":"print","printNotAllowed":false,"taggedPdf":1,"xdpTemplate":"ZYEMR_NRL_TREAT_SHEET_C/ZYEMR_NRL_TREAT_SHEET_C"}' ).
          CATCH  cx_web_message_error   INTO DATA(lx_msg_error).

        ENDTRY.
        "set request method and execute request
        TRY.
            DATA(lo_web_http_response3) = lo_web_http_client3->execute( if_web_http_client=>get ).
          CATCH cx_web_http_client_error  INTO DATA(lx_httpclnt).

        ENDTRY.
        DATA(lv_response3) = lo_web_http_response3->get_text( ).
*        data(lv_xml) = cl_web_http_utility=>encode_base64( LO_WEB_HTTP_RESPONSE3 )

      CATCH cx_http_dest_provider_error cx_web_http_client_error cx_web_message_error.
        "error handling
    ENDTRY.


    DATA lr_data2 TYPE REF TO data.
    lr_data2 = /ui2/cl_json=>generate(
  json = lv_response3
  pretty_name = /ui2/cl_json=>pretty_mode-camel_case
).
    IF lr_data2 IS BOUND.
      ASSIGN lr_data2->* TO FIELD-SYMBOL(<data2_opd>).
      __json2abap(
          EXPORTING
            ir_input_data = <data2_opd>
          CHANGING
            cr_abap_data = rs_template
      ).
    ENDIF.
**********************************************************************

**********************************************************************
    DATA(ls_output) = lo_xml_conv->get_output(  ).

    TRY.
        cl_fp_ads_util=>render_pdf(
          EXPORTING
            iv_locale       = 'en_US'
*            IV_PQ_NAME      = 'PRINT_QUEUE'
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
*    LOOP AT lt_pdf INTO ls_pdf.
*      lv_pdf = |{ lv_pdf }| && |{ ls_pdf-pdf_c }|.
*    ENDLOOP.
    <fs_nrm_emg_trt_sht_pdf>-c_attachment = lv_pdf.
    <fs_nrm_emg_trt_sht_pdf>-mimetype = 'APPLICATION/PDF'.

    CONCATENATE <fs_nrm_emg_trt_sht_pdf>-episodeid '_C.PDF' INTO <fs_nrm_emg_trt_sht_pdf>-c_filename.

    MODIFY ENTITIES OF zhims_i_emr_nrl_treat_sht IN LOCAL MODE
    ENTITY zhims_i_emr_nrl_treat_sht
    UPDATE FIELDS ( c_attachment mimetype c_filename )
    WITH CORRESPONDING #( lt_nrm_emg_trt_sht_pdf )
    REPORTED DATA(report_pdf)
    FAILED DATA(failed_pdf).
  ENDMETHOD.

ENDCLASS.
