*CLASS LHC_ZHIMS_I_ZOPD_DOC_MEDC DEFINITION INHERITING FROM CL_ABAP_BEHAVIOR_HANDLER.
*
*  PRIVATE SECTION.
*
*    METHODS PRESCRIPTION FOR DETERMINE ON SAVE
*      IMPORTING KEYS FOR ZHIMS_I_ZOPD_DOC_MEDC~PRESCRIPTION.
*
*ENDCLASS.
*
*CLASS LHC_ZHIMS_I_ZOPD_DOC_MEDC IMPLEMENTATION.
*
**  METHOD PRESCRIPTION.
**    DATA : IT_PRESC TYPE STANDARD TABLE OF ZHIMS_I_ZOPD_DOC_PRESC WITH UNIQUE SORTED KEY KEY COMPONENTS  OPDBILL  .
**    IT_PRESC = CORRESPONDING #( KEYS DISCARDING DUPLICATES MAPPING OPDBILL = OPDBILL  ).
**    MODIFY ENTITIES OF ZHIMS_I_ZOPD_DOC_PRESC IN LOCAL MODE
**      ENTITY ZHIMS_I_ZOPD_DOC_PRESC
***      EXECUTE PRINTPRESCRIPTION
**      EXECUTE PRINT_PRESC
**      FROM CORRESPONDING #( IT_PRESC )
**      REPORTED DATA(LV_REPORT).
**
**  ENDMETHOD.
*
*ENDCLASS.



CLASS lhc_zhims_i_zopd_doc_presc DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.

    METHODS get_instance_authorizations FOR INSTANCE AUTHORIZATION
      IMPORTING keys REQUEST requested_authorizations FOR zhims_i_zopd_doc_presc RESULT result.
    METHODS get_instance_features FOR INSTANCE FEATURES
      IMPORTING keys REQUEST requested_features FOR zhims_i_zopd_doc_presc RESULT result.
    METHODS createprescno FOR DETERMINE ON MODIFY
      IMPORTING keys FOR zhims_i_zopd_doc_presc~createprescno.
    METHODS opdnursdetl FOR DETERMINE ON MODIFY
      IMPORTING keys FOR zhims_i_zopd_doc_presc~opdnursdetl.
*    METHODS PRINTPRESCRIPTION FOR MODIFY
*      IMPORTING KEYS FOR ACTION ZHIMS_I_ZOPD_DOC_PRESC~PRINTPRESCRIPTION.
    METHODS get_global_authorizations FOR GLOBAL AUTHORIZATION
      IMPORTING REQUEST requested_authorizations FOR zhims_i_zopd_doc_presc RESULT result.
    METHODS print_presc FOR MODIFY
      IMPORTING keys FOR ACTION zhims_i_zopd_doc_presc~print_presc.
    METHODS earlynumbering_cba_med FOR NUMBERING
      IMPORTING entities FOR CREATE zhims_i_zopd_doc_presc\_med.

    METHODS earlynumbering_cba_ser FOR NUMBERING
      IMPORTING entities FOR CREATE zhims_i_zopd_doc_presc\_ser.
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
        RETURNING VALUE(ro_response) TYPE REF TO if_web_http_response.

ENDCLASS.

CLASS lhc_zhims_i_zopd_doc_presc IMPLEMENTATION.
  METHOD __close_request.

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
  METHOD get_instance_authorizations.
  ENDMETHOD.

  METHOD earlynumbering_cba_med.
    SELECT opdbill, slno FROM zopd_pre_meddt
      FOR ALL ENTRIES IN @entities
      WHERE opdbill = @entities-opdbill
       INTO TABLE @DATA(lt_tab).
    DATA lv_itemno TYPE zopd_doc_ser-slno.
    DATA(lt_final_keys) = entities.
    LOOP AT lt_final_keys INTO DATA(ls_final_key) .

      SELECT MAX( slno ) FROM zopd_doc_pre_med
       WHERE opdbill = @ls_final_key-opdbill
       INTO @DATA(lv_itemno_db).

      SELECT MAX( slno ) FROM @lt_tab AS itemkeys
       WHERE opdbill = @ls_final_key-opdbill
       INTO @DATA(lv_itemno_dt).

      SORT : ls_final_key-%target BY slno ASCENDING.
      LOOP AT ls_final_key-%target INTO DATA(ls_item).

        IF ls_item-%is_draft = if_abap_behv=>mk-on.
          lv_itemno = lv_itemno_dt + 1.
        ELSE.
          lv_itemno = lv_itemno_db + 1.
          lv_itemno_db += 1.
        ENDIF.
        ls_item-slno = lv_itemno.
        ls_item-opdbill = ls_final_key-opdbill.

        APPEND VALUE #( %cid = ls_item-%cid  %is_draft = ls_item-%is_draft %key = ls_item-%key  ) TO mapped-zhims_i_zopd_doc_medc.

      ENDLOOP.
      CLEAR : lv_itemno_db.
    ENDLOOP.
  ENDMETHOD.

  METHOD earlynumbering_cba_ser.
    SELECT opd_bill, slno FROM zopd_sev_dt
      FOR ALL ENTRIES IN @entities
      WHERE opd_bill = @entities-opdbill
      INTO TABLE @DATA(lt_tab).

    DATA lv_itemno TYPE zopd_doc_ser-slno.
    DATA(lt_final_keys) = entities.

    LOOP AT lt_final_keys INTO DATA(ls_final_key) .
      SELECT MAX( slno ) FROM zopd_doc_ser
            WHERE opd_bill = @ls_final_key-opdbill
            INTO @DATA(lv_itemno_db).

      SELECT MAX( slno ) FROM @lt_tab AS itemkeys
       WHERE opd_bill = @ls_final_key-opdbill
       INTO @DATA(lv_itemno_dt).

      SORT : ls_final_key-%target BY slno ASCENDING.

      LOOP AT ls_final_key-%target INTO DATA(ls_item).

        IF ls_item-%is_draft = if_abap_behv=>mk-on.
          lv_itemno = lv_itemno_dt + 1.
        ELSE.
          lv_itemno = lv_itemno_db + 1.
          lv_itemno_db += 1.
        ENDIF.

        ls_item-slno = lv_itemno.
        ls_item-opd_bill = ls_final_key-opdbill.
        APPEND VALUE #( %cid = ls_item-%cid  %is_draft = ls_item-%is_draft %key = ls_item-%key  ) TO mapped-zhims_i_zopd_doc_ser.

      ENDLOOP.
      CLEAR : lv_itemno_db.
    ENDLOOP.

  ENDMETHOD.

  METHOD get_instance_features.
    READ ENTITIES OF zhims_i_zopd_doc_presc IN LOCAL MODE
        ENTITY  zhims_i_zopd_doc_presc
        ALL FIELDS WITH CORRESPONDING #( keys ) RESULT DATA(it_presc).

    TRY.
        DATA(lv_user_bp) = cl_abap_context_info=>get_user_business_partner_id( ).
      CATCH cx_abap_context_info_error.
        ""handle exception
    ENDTRY.
    SELECT SINGLE * FROM zauth_admin_tab
    WHERE appname = 'OPDPRESC'
    AND userid = @lv_user_bp
    INTO @DATA(ls_auth).

    SELECT FROM zvh_proposal_admi FIELDS value_position, value_low  INTO TABLE @DATA(lt_admi).
    SORT: lt_admi BY value_position.
    DATA(lv_planned) = lt_admi[ 1 ]-value_low.



    LOOP AT it_presc INTO DATA(wa_presc).
      SELECT SINGLE * FROM zopd_doc_presc WHERE opdbill = @wa_presc-opdbill
      INTO @DATA(docpresc_db).
      APPEND VALUE #(
          %tky = wa_presc-%tky

          %field-admdate  = COND #( WHEN wa_presc-proposaladm =  lv_planned
                                         THEN if_abap_behv=>fc-f-unrestricted
                                         ELSE if_abap_behv=>fc-f-read_only )
          %update = COND #( WHEN ls_auth-updateflag = abap_true OR docpresc_db IS INITIAL
                            THEN if_abap_behv=>fc-o-enabled
                            ELSE if_abap_behv=>fc-o-disabled )
          %action-edit = COND #( WHEN ls_auth-updateflag = abap_true OR docpresc_db IS INITIAL
                            THEN if_abap_behv=>fc-o-enabled
                            ELSE if_abap_behv=>fc-o-disabled )
          %delete = COND #( WHEN ls_auth-deleteflag = abap_true OR docpresc_db IS INITIAL
                            THEN if_abap_behv=>fc-o-enabled
                            ELSE if_abap_behv=>fc-o-disabled )
          ) TO result.
    ENDLOOP.
  ENDMETHOD.

  METHOD createprescno.
    DATA lv_presc TYPE zhims_i_zopd_doc_presc-prescno.
    DATA: c_code TYPE string VALUE 'PR'.

    SELECT MAX( prescno ) FROM zopd_doc_presc INTO @DATA(max_prescno).
    SELECT MAX( prescno ) FROM zopd_doc_predt INTO @DATA(max_prescno_dt).
    DATA(id_max) = CONV i( max_prescno+2(8) ).
    DATA(id_max1) = CONV i( max_prescno_dt+2(8) ).
    IF max_prescno IS INITIAL .
      IF id_max1 IS INITIAL.
        id_max = 90000000.
      ELSE.
        id_max = id_max1.
      ENDIF.
    ELSEIF id_max1 GE id_max.
      id_max = id_max1.
      id_max = id_max + 1.
    ELSE.
      id_max = id_max + 1.
    ENDIF.

    lv_presc =  |{ c_code }|  && |{ id_max }|.

    READ ENTITIES OF zhims_i_zopd_doc_presc IN LOCAL MODE
         ENTITY  zhims_i_zopd_doc_presc
         ALL FIELDS WITH CORRESPONDING #( keys ) RESULT DATA(it_presc).

    MODIFY ENTITIES OF   zhims_i_zopd_doc_presc IN LOCAL MODE
    ENTITY zhims_i_zopd_doc_presc
    UPDATE FIELDS ( prescno )
    WITH VALUE #( FOR wa_presc IN it_presc (
                                %key = wa_presc-%key
                                %is_draft = wa_presc-%is_draft
                                prescno = lv_presc
                                %control = VALUE #(
                                prescno = if_abap_behv=>mk-on
                                ) ) ).



  ENDMETHOD.

  METHOD opdnursdetl.
    READ ENTITIES OF zhims_i_zopd_doc_presc IN LOCAL MODE
          ENTITY  zhims_i_zopd_doc_presc
          ALL FIELDS WITH CORRESPONDING #( keys ) RESULT DATA(it_presc).
    LOOP AT it_presc INTO DATA(wa_presc).
      SELECT SINGLE * FROM zhims_i_zopd_nursing_station WHERE opdbill = @wa_presc-opdbill INTO @DATA(ls_nurs_detl).
      SELECT SINGLE * FROM zopd_bill WHERE opd_bill = @wa_presc-opdbill INTO @DATA(ls_payer).
*      SELECT SINGLE name FROM zpayer_rate_hd WHERE payer = @ls_payer-payer
*      AND uhid = @ls_payer-payeruhid INTO @DATA(lv_payername).
      MODIFY ENTITIES OF   zhims_i_zopd_doc_presc IN LOCAL MODE
 ENTITY zhims_i_zopd_doc_presc
 UPDATE FIELDS ( patientname payername gender patientid opddate doctorname doctorid bodytemp
                 bodypres resprate height weight spo2 pulse capbldgluco
                 bmi headcircum bodysur                              )
 WITH VALUE #( (
                             %key = wa_presc-%key
                             %is_draft = wa_presc-%is_draft
                             patientname = ls_nurs_detl-patientname
                             payername   = ls_payer-payername
                             gender      = ls_nurs_detl-gender
                             patientid   = ls_nurs_detl-patientid
                             opddate     = ls_nurs_detl-opddate
                             doctorname  = ls_nurs_detl-doctorname
                             doctorid    = ls_nurs_detl-doctorid
                             bodytemp    = ls_nurs_detl-bodytemp
                             bodypres    = ls_nurs_detl-bodypres
                             resprate    = ls_nurs_detl-resprate
                             height      = ls_nurs_detl-height
                             weight      = ls_nurs_detl-weight
                             spo2        = ls_nurs_detl-spo2
                             pulse       = ls_nurs_detl-pulse
                             capbldgluco = ls_nurs_detl-capbldgluco
                             bmi         = ls_nurs_detl-bmi
                             headcircum  = ls_nurs_detl-headcircum
                             bodysur     = ls_nurs_detl-bodysur
                             %control = VALUE #(
                             patientname = if_abap_behv=>mk-on
                             payername   = if_abap_behv=>mk-on
                             gender      = if_abap_behv=>mk-on
                             patientid   = if_abap_behv=>mk-on
                             opddate     = if_abap_behv=>mk-on
                             doctorname  = if_abap_behv=>mk-on
                             doctorid    = if_abap_behv=>mk-on
                             bodytemp    = if_abap_behv=>mk-on
                             bodypres    = if_abap_behv=>mk-on
                             resprate    = if_abap_behv=>mk-on
                             height      = if_abap_behv=>mk-on
                             weight      = if_abap_behv=>mk-on
                             spo2        = if_abap_behv=>mk-on
                             pulse       = if_abap_behv=>mk-on
                             capbldgluco = if_abap_behv=>mk-on
                             bmi         = if_abap_behv=>mk-on
                             headcircum  = if_abap_behv=>mk-on
                             bodysur     = if_abap_behv=>mk-on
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
    WHERE appname = 'OPDPRESC'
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
*    IF  requested_authorizations-%action-edit = if_abap_behv=>mk-on.
*      IF ls_auth-updateflag = abap_true.
*        result-%update =  if_abap_behv=>auth-allowed.
*      ELSE.
*        result-%update =  if_abap_behv=>auth-unauthorized .
*      ENDIF.
*    ENDIF.
    IF requested_authorizations-%delete = if_abap_behv=>mk-on.
      IF ls_auth-deleteflag = abap_true.
        result-%delete =  if_abap_behv=>auth-allowed.
      ELSE.
        result-%delete =  if_abap_behv=>auth-unauthorized .
      ENDIF.
    ENDIF."


  ENDMETHOD.

  METHOD print_presc.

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
      BEGIN OF ty_form_body,
        form_name   TYPE c LENGTH 30,
        description TYPE c LENGTH 280,
        note        TYPE c LENGTH 30,
      END OF ty_form_body,
      BEGIN OF ty_version_history,
        version_object_id      TYPE string,
        version_number         TYPE string,
        is_latest_version      TYPE abap_boolean,
        last_modification_date TYPE string,
      END OF ty_version_history.

    TYPES : BEGIN OF ty_inv_txt,
              inv_text TYPE c LENGTH 100,
            END OF ty_inv_txt.
    TYPES : BEGIN OF ty_inv_item,
              inv_sugg TYPE maktx,
            END OF ty_inv_item.
    TYPES : BEGIN OF ty_med_txt,
              medictext TYPE c LENGTH 100,
            END OF ty_med_txt.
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
    TYPES : BEGIN OF ty_oedema,
              oedema    TYPE c LENGTH 20,
              oedemaval TYPE c LENGTH 3,
            END OF ty_oedema.
    TYPES : BEGIN OF ty_pallor,
              pallor    TYPE c LENGTH 20,
              pallorval TYPE c LENGTH 3,
            END OF ty_pallor.
    TYPES : BEGIN OF ty_icterus,
              icterus    TYPE c LENGTH 20,
              icterusval TYPE c LENGTH 3,
            END OF ty_icterus.
    TYPES : BEGIN OF ty_clubbing,
              clubbing    TYPE c LENGTH 20,
              clubbingval TYPE c LENGTH 3,
            END OF ty_clubbing.
    TYPES : BEGIN OF ty_lymphedema,
              lymphedema    TYPE c LENGTH 20,
              lymphedemaval TYPE c LENGTH 3,
            END OF ty_lymphedema.
    TYPES : BEGIN OF ty_nutriscreen,
              nutritionalscreen    TYPE c LENGTH 20,
              nutritionalscreenval TYPE c LENGTH 3,
            END OF ty_nutriscreen.
    DATA: wa_meditem TYPE ty_med_item,
          it_meditem TYPE TABLE OF ty_med_item.
    DATA: wa_invitem TYPE ty_inv_item,
          it_invitem TYPE TABLE OF ty_inv_item.
    DATA: wa_invtxt TYPE ty_inv_txt,
          it_invtxt TYPE TABLE OF ty_inv_txt.
    DATA: wa_medtxt TYPE ty_med_txt,
          it_medtxt TYPE TABLE OF ty_med_txt.
    DATA: wa_medhead TYPE ty_med_head,
          it_medhead TYPE TABLE OF ty_med_head.
    DATA: wa_note TYPE ty_note,
          it_note TYPE TABLE OF ty_note.
    DATA: wa_ode TYPE ty_oedema,
          it_ode TYPE TABLE OF ty_oedema.
    DATA: wa_pal TYPE ty_pallor,
          it_pal TYPE TABLE OF ty_pallor.
    DATA: wa_ict TYPE ty_icterus,
          it_ict TYPE TABLE OF ty_icterus.
    DATA: wa_clu TYPE ty_clubbing,
          it_clu TYPE TABLE OF ty_clubbing.
    DATA: wa_lym TYPE ty_lymphedema,
          it_lym TYPE TABLE OF ty_lymphedema.
    DATA: wa_nut TYPE ty_nutriscreen,
          it_nut TYPE TABLE OF ty_nutriscreen.

    TYPES: BEGIN OF ty_xml,
             opd_bill       TYPE zadm_id,
             patname        TYPE zpatient_name,
             doc_name       TYPE zdoctorname,
             bill_date      TYPE zdate,
             pat_age        TYPE zage,
             uhid           TYPE zadm_id,
             gender         TYPE zgender,
             vist_date      TYPE zdate,
             payername      TYPE c LENGTH 100,
             cap_blood_glu  TYPE c LENGTH 10,
             pulse          TYPE c LENGTH 10,
             height         TYPE c LENGTH 10,
             past_med       TYPE c LENGTH 1000,
             gen_exam       TYPE c LENGTH 1000,
             oedema         TYPE c LENGTH 1000,
             his_all        TYPE c LENGTH 1000,
             fam_social     TYPE c LENGTH 1000,
             pre_med        TYPE c LENGTH 1000,
             past_inv       TYPE c LENGTH 1000,
             loc_exam       TYPE c LENGTH 1000,
             o_row          TYPE STANDARD TABLE OF ty_oedema WITH NON-UNIQUE DEFAULT KEY,
             p_row          TYPE STANDARD TABLE OF ty_pallor WITH NON-UNIQUE DEFAULT KEY,
             i_row          TYPE STANDARD TABLE OF ty_icterus WITH NON-UNIQUE DEFAULT KEY,
             c_row          TYPE STANDARD TABLE OF ty_clubbing WITH NON-UNIQUE DEFAULT KEY,
             l_row          TYPE STANDARD TABLE OF ty_lymphedema WITH NON-UNIQUE DEFAULT KEY,
             n_row          TYPE STANDARD TABLE OF ty_nutriscreen WITH NON-UNIQUE DEFAULT KEY,
             system_exam    TYPE c LENGTH 5000,
             weight         TYPE c LENGTH 10,
             body_temp      TYPE c LENGTH 10,
             bmi            TYPE c LENGTH 10,
             resp_rate      TYPE c LENGTH 10,
             bp             TYPE c LENGTH 10,
             head_circum    TYPE c LENGTH 1000,
             chief_comp     TYPE c LENGTH 1000,
             conser_mangtxt TYPE c LENGTH 100,
             conser_mang    TYPE c LENGTH 100,
             protext        TYPE c LENGTH 100,
             prodate        TYPE zdate,
             remarks        TYPE c LENGTH 1000,
             if_other       TYPE c LENGTH 1000,
             doc_name2      TYPE zdoctorname,
             doc_degree     TYPE c LENGTH 1000,
             doc_reg        TYPE c LENGTH 1000,
             inv_txt        TYPE STANDARD TABLE OF ty_inv_txt WITH NON-UNIQUE DEFAULT KEY,
             inv_item       TYPE STANDARD TABLE OF ty_inv_item WITH NON-UNIQUE DEFAULT KEY,
             med_txt        TYPE STANDARD TABLE OF ty_med_txt WITH NON-UNIQUE DEFAULT KEY,
             med_head       TYPE STANDARD TABLE OF ty_med_head WITH NON-UNIQUE DEFAULT KEY,
             med_item       TYPE STANDARD TABLE OF ty_med_item WITH NON-UNIQUE DEFAULT KEY,

           END OF ty_xml.
    DATA : it_xml TYPE STANDARD TABLE OF ty_xml,
           wa_xml TYPE ty_xml
           .
    TYPES: BEGIN OF ty_xml_presc,

             opd_bill      TYPE zadm_id,
             patname       TYPE zpatient_name,
             doc_name      TYPE zdoctorname,
             bill_date     TYPE zdate,
             pat_age       TYPE c LENGTH 100,
             uhid          TYPE zadm_id,
             gender        TYPE zgender,
             vist_date     TYPE zdate,
             payername     TYPE c LENGTH 120,
             spo           TYPE c LENGTH 10,
             body_surface  TYPE c LENGTH 10,
             anyproposal   TYPE c LENGTH 100,
             anyprodata    TYPE c LENGTH 1000,
             follow_date   TYPE c LENGTH 11,
             cap_blood_glu TYPE c LENGTH 10,
             pulse         TYPE c LENGTH 10,
             height        TYPE c LENGTH 10,
             past_med      TYPE c LENGTH 1000,
             gen_exam      TYPE c LENGTH 1000,
             his_all       TYPE c LENGTH 1000,
             fam_social    TYPE c LENGTH 1000,
             pre_med       TYPE c LENGTH 1000,
             past_inv      TYPE c LENGTH 1000,
             loc_exam      TYPE c LENGTH 1000,
             gcs_score     TYPE c LENGTH 1000,
             past_medtxt   TYPE c LENGTH 100,
             gen_examtxt   TYPE c LENGTH 100,
             his_alltxt    TYPE c LENGTH 100,
             fam_socialtxt TYPE c LENGTH 100,
             pre_medtxt    TYPE c LENGTH 100,
             past_invtxt   TYPE c LENGTH 100,
             loc_examtxt   TYPE c LENGTH 100,
             gcs_scoretxt  TYPE c LENGTH 100,
             o_row         TYPE STANDARD TABLE OF ty_oedema WITH NON-UNIQUE DEFAULT KEY,
             p_row         TYPE STANDARD TABLE OF ty_pallor WITH NON-UNIQUE DEFAULT KEY,
             i_row         TYPE STANDARD TABLE OF ty_icterus WITH NON-UNIQUE DEFAULT KEY,
             c_row         TYPE STANDARD TABLE OF ty_clubbing WITH NON-UNIQUE DEFAULT KEY,
             l_row         TYPE STANDARD TABLE OF ty_lymphedema WITH NON-UNIQUE DEFAULT KEY,
             n_row         TYPE STANDARD TABLE OF ty_nutriscreen WITH NON-UNIQUE DEFAULT KEY,
*             cnstxt        TYPE c LENGTH 25,
             cnsvalue      TYPE c LENGTH 1000,
*             cvstxt        TYPE c LENGTH 25,
             cvs           TYPE c LENGTH 1000,
*             otherstxt     TYPE c LENGTH 25,
             others        TYPE c LENGTH 1000,
*             obgtxt        TYPE c LENGTH 25,
             obg           TYPE c LENGTH 1000,
*             resp_systxt   TYPE c LENGTH 25,
             resp_sys      TYPE c LENGTH 1000,
*             diosistxt     TYPE c LENGTH 25,
             diosis        TYPE c LENGTH 1000,
*             per_abdtxt    TYPE c LENGTH 25,
             per_abdo      TYPE c LENGTH 1000,
*             maternaltxt   TYPE c LENGTH 30,
             maternal      TYPE c LENGTH 1000,
             weight        TYPE c LENGTH 10,
             body_temp     TYPE c LENGTH 10,
             bmi           TYPE c LENGTH 10,
             resp_rate     TYPE c LENGTH 10,
             bp            TYPE c LENGTH 10,
             head_circum   TYPE c LENGTH 1000,
             chief_comp    TYPE c LENGTH 1000,
             conser_mang   TYPE c LENGTH 1000,
             prodate       TYPE c LENGTH 11,
             remarks       TYPE c LENGTH 1000,
             if_other      TYPE c LENGTH 1000,
             doc_name2     TYPE zdoctorname,
             doc_degree    TYPE c LENGTH 1000,
             doc_reg       TYPE c LENGTH 1000,
             inv_text      TYPE STANDARD TABLE OF ty_inv_txt WITH NON-UNIQUE DEFAULT KEY,
             inv_item      TYPE STANDARD TABLE OF ty_inv_item WITH NON-UNIQUE DEFAULT KEY,
             med_txt       TYPE STANDARD TABLE OF ty_med_txt WITH NON-UNIQUE DEFAULT KEY,
             med_head      TYPE STANDARD TABLE OF ty_med_head WITH NON-UNIQUE DEFAULT KEY,
             med_item      TYPE STANDARD TABLE OF ty_med_item WITH NON-UNIQUE DEFAULT KEY,
             note          TYPE STANDARD TABLE OF ty_note WITH NON-UNIQUE DEFAULT KEY,
           END OF ty_xml_presc.
    DATA : it_xml_presc       TYPE STANDARD TABLE OF ty_xml_presc,
           wa_xml_presc       TYPE ty_xml_presc,

           tt_templates_presc TYPE STANDARD TABLE OF ty_template_body WITH KEY template_name,

           tt_forms_presc     TYPE STANDARD TABLE OF ty_form_body WITH KEY form_name,

           tt_versions_presc  TYPE STANDARD TABLE OF ty_version_history WITH KEY version_object_id.

    DATA: rs_form_presc TYPE ty_form_body.
    DATA: rs_template_presc TYPE ty_template_body.
    DATA http_header_fields  TYPE if_web_http_request=>name_value_pairs  .
    DATA tpuser TYPE string.
    DATA tppassword TYPE string.
    DATA:
          l_lf(1) TYPE c VALUE cl_abap_char_utilities=>newline.
    DATA: lv_cdate TYPE datum .

    DATA: e_months TYPE i,
          e_days   TYPE i,
          e_years  TYPE i,
          e_year   TYPE string,
          e_month  TYPE string,
          e_day    TYPE string.
**********************************************************************************************************
    DATA(sys_date) = cl_abap_context_info=>get_system_date( ).
    TRY.
        DATA(time_zone) = cl_abap_context_info=>get_user_time_zone( ).
      CATCH cx_abap_context_info_error.
        "handle exception
    ENDTRY.
    GET TIME STAMP FIELD DATA(systime).
    CONVERT TIME STAMP systime TIME ZONE time_zone INTO TIME DATA(systime_local).

    READ ENTITIES OF zhims_i_zopd_doc_presc IN LOCAL MODE
     ENTITY zhims_i_zopd_doc_presc
     ALL FIELDS
     WITH CORRESPONDING #(  keys )
     RESULT DATA(it_presc_pdf).

    READ ENTITIES OF zhims_i_zopd_doc_presc IN LOCAL MODE
    ENTITY zhims_i_zopd_doc_presc BY \_med
    ALL FIELDS
    WITH CORRESPONDING #( keys )
    RESULT DATA(it_med_pdf).

    READ ENTITIES OF zhims_i_zopd_doc_presc IN LOCAL MODE
    ENTITY zhims_i_zopd_doc_presc BY \_ser
    ALL FIELDS
    WITH CORRESPONDING #( keys )
    RESULT DATA(it_ser_pdf).

    SORT it_med_pdf BY slno.
    SORT it_ser_pdf BY slno.
    LOOP AT it_presc_pdf ASSIGNING FIELD-SYMBOL(<fs_presc_pdf>).
      SELECT SINGLE concatenated_add FROM zhims_i_patient_reg
            WHERE customerid EQ @<fs_presc_pdf>-patientid INTO @DATA(lv_add).

      SELECT SINGLE zage , zage_unit FROM zhims_i_patient_reg
  WHERE customerid EQ @<fs_presc_pdf>-patientid INTO ( @DATA(lv_age), @DATA(lv_ageunit)  ).
      SELECT SINGLE upper( zloc_detl ) FROM zpatient_reg WHERE customerid =  @<fs_presc_pdf>-patientid  INTO @DATA(lv_location).
      SELECT SINGLE zdob FROM zhims_i_patient_reg WHERE customerid EQ @<fs_presc_pdf>-patientid INTO @DATA(lv_dob).
      SELECT  SINGLE  zdate FROM zhims_i_opd_bill
     WHERE opd_bill EQ @<fs_presc_pdf>-opdbill INTO @DATA(lv_bill_dt).

      SELECT  SINGLE  book_date FROM zhims_i_clinicz_book
     WHERE opd_id EQ @<fs_presc_pdf>-opdbill
     AND    docname EQ @<fs_presc_pdf>-doctorname INTO @DATA(lv_visit_dt).

      SELECT SINGLE zgender FROM zhims_i_patient_reg
  WHERE customerid EQ @<fs_presc_pdf>-patientid INTO @DATA(lv_sex).
      DATA(obj_class) = NEW zdate_to_age(  ).
      lv_cdate = sys_date.
      obj_class->date_to_age( EXPORTING i_from_date = lv_dob i_to_date = lv_cdate IMPORTING e_age_years = e_years e_age_months = e_months e_age_days = e_days ).
      e_year = e_years.
      e_month = e_months.
      e_day = e_days.
      wa_xml_presc-opd_bill        = <fs_presc_pdf>-opdbill     .
      wa_xml_presc-patname         = <fs_presc_pdf>-patientname   .
      wa_xml_presc-doc_name        = <fs_presc_pdf>-doctorname   .
      wa_xml_presc-bill_date       =  lv_bill_dt  .
      wa_xml_presc-uhid            = <fs_presc_pdf>-patientid   .
      wa_xml_presc-gender          = <fs_presc_pdf>-gender   .
      SHIFT lv_age LEFT DELETING LEADING '0'.
      IF lv_dob IS NOT INITIAL.
        IF e_year IS NOT INITIAL AND e_month IS NOT INITIAL AND e_day IS NOT INITIAL.
          CONCATENATE e_year 'Year(s)' e_month 'Month(s)' e_day 'Day(s)' INTO wa_xml_presc-pat_age SEPARATED BY space.
        ELSEIF e_year IS INITIAL AND e_month IS NOT INITIAL AND e_day IS NOT INITIAL.
          CONCATENATE  e_month 'Month(s)' e_day 'Day(s)' INTO wa_xml_presc-pat_age SEPARATED BY space.
        ELSEIF e_year IS INITIAL AND e_month IS INITIAL AND e_day IS NOT INITIAL .
          CONCATENATE e_day 'Day(s)' INTO wa_xml_presc-pat_age SEPARATED BY space.
        ENDIF.
      ELSE.
        CONCATENATE lv_age lv_ageunit INTO wa_xml_presc-pat_age SEPARATED BY space.
      ENDIF.

*      wa_xml_presc-pat_age         = lv_age   .
      wa_xml_presc-vist_date       = lv_visit_dt   .
      wa_xml_presc-payername       = <fs_presc_pdf>-payername   .
      wa_xml_presc-spo             = <fs_presc_pdf>-spo2.
      wa_xml_presc-body_surface    = <fs_presc_pdf>-bodysur.
      wa_xml_presc-cap_blood_glu   = <fs_presc_pdf>-capbldgluco   .
      wa_xml_presc-pulse           = <fs_presc_pdf>-pulse   .
      wa_xml_presc-height          =  <fs_presc_pdf>-height   .
      wa_xml_presc-body_temp       = <fs_presc_pdf>-bodytemp   .
      wa_xml_presc-bmi             = <fs_presc_pdf>-bmi   .
      wa_xml_presc-weight          =  <fs_presc_pdf>-weight   .
      wa_xml_presc-resp_rate       =  <fs_presc_pdf>-resprate  .
      wa_xml_presc-bp              =  <fs_presc_pdf>-bodypres   .
      wa_xml_presc-head_circum     = <fs_presc_pdf>-headcircum   .
      wa_xml_presc-chief_comp      = <fs_presc_pdf>-cheifcompl   .
      IF <fs_presc_pdf>-famsochis IS NOT INITIAL.
        wa_xml_presc-fam_socialtxt = 'FAMILY OR SOCIAL HISTORY :'.
        wa_xml_presc-fam_social      = <fs_presc_pdf>-famsochis.
      ENDIF.
      IF <fs_presc_pdf>-premed IS NOT INITIAL.
        wa_xml_presc-pre_medtxt         = 'PREVIOUS MEDICATION :'.
        wa_xml_presc-pre_med         = <fs_presc_pdf>-premed.
      ENDIF.
      IF <fs_presc_pdf>-pastinves IS NOT INITIAL.
        wa_xml_presc-past_invtxt        = 'PAST INVESTIGATION :'.
        wa_xml_presc-past_inv        = <fs_presc_pdf>-pastinves.
      ENDIF.
      IF <fs_presc_pdf>-allergihis IS NOT INITIAL.
        wa_xml_presc-his_alltxt         = 'HISTORY OF ALLERGIES :'.
        wa_xml_presc-his_all         = <fs_presc_pdf>-allergihis   .
      ENDIF.
      IF <fs_presc_pdf>-pastmedhis IS NOT INITIAL.
        wa_xml_presc-past_medtxt        = 'PAST MEDICAL/SURGICAL HISTORY :'.
        wa_xml_presc-past_med        = <fs_presc_pdf>-pastmedhis.
      ENDIF.
      IF <fs_presc_pdf>-genexam IS NOT INITIAL.
        wa_xml_presc-gen_examtxt        = 'GENERAL EXAMINATION  :' .
        wa_xml_presc-gen_exam        = <fs_presc_pdf>-genexam   .
      ENDIF.
      IF <fs_presc_pdf>-loclexm IS NOT INITIAL.
        wa_xml_presc-loc_examtxt        = 'LOCAL EXAMINATION :'  .
        wa_xml_presc-loc_exam        = <fs_presc_pdf>-loclexm   .
      ENDIF.
      IF <fs_presc_pdf>-gcs IS NOT INITIAL.
        wa_xml_presc-gcs_scoretxt       = 'GCS SCORE :'.
        wa_xml_presc-gcs_score       = <fs_presc_pdf>-gcs.
      ENDIF.

      wa_xml_presc-remarks         = <fs_presc_pdf>-remarks.
      wa_xml_presc-if_other        = <fs_presc_pdf>-ifother.
      DATA(followdate) = | { <fs_presc_pdf>-followdate DATE = USER } |.
      wa_xml_presc-follow_date     = followdate.
      wa_xml_presc-doc_name2       = <fs_presc_pdf>-doctorname.
      SELECT SINGLE * FROM zvh_doctors WHERE doctorid = @<fs_presc_pdf>-doctorid
      INTO @DATA(doc_details).
      wa_xml_presc-doc_degree  = doc_details-doctordegree.
      wa_xml_presc-doc_reg  = doc_details-doctorreg.
      IF <fs_presc_pdf>-anyprosurgpro IS NOT INITIAL.
        wa_xml_presc-anyproposal = 'ANY PROPOSED SURGERY/ PROCEDURE :'.
        wa_xml_presc-anyprodata  = <fs_presc_pdf>-anyprosurgpro.
      ENDIF.
      IF <fs_presc_pdf>-consermang IS  NOT INITIAL.
        wa_xml_presc-conser_mang = <fs_presc_pdf>-consermang.
      ENDIF.
      IF <fs_presc_pdf>-admdate IS  NOT INITIAL.
        DATA(prodate) = | { <fs_presc_pdf>-admdate DATE = USER } |.
        wa_xml_presc-prodate = prodate.
      ELSE.
        wa_xml_presc-prodate = 'NO'.
      ENDIF.
      IF <fs_presc_pdf>-oedema        IS NOT INITIAL.
        wa_ode-oedema         = 'OEDEMA'.
        wa_ode-oedemaval = <fs_presc_pdf>-oedema.
        APPEND wa_ode TO it_ode.
        CLEAR : wa_ode.
      ENDIF.
      IF <fs_presc_pdf>-pallor        IS NOT INITIAL.
        wa_pal-pallor         = 'PALLOR'.
        wa_pal-pallorval = <fs_presc_pdf>-pallor.
        APPEND wa_pal TO it_pal.
        CLEAR : wa_pal.
      ENDIF.
      IF <fs_presc_pdf>-icterus        IS NOT INITIAL.
        wa_ict-icterus         = 'ICTERUS'.
        wa_ict-icterusval = <fs_presc_pdf>-icterus.
        APPEND wa_ict TO it_ict.
        CLEAR : wa_ict.
      ENDIF.
      IF <fs_presc_pdf>-clubbing         IS NOT INITIAL.
        wa_clu-clubbing         = 'CLUBBING'.
        wa_clu-clubbingval = <fs_presc_pdf>-clubbing.
        APPEND wa_clu TO it_clu.
        CLEAR : wa_clu.
      ENDIF.
      IF <fs_presc_pdf>-lymphedema       IS NOT INITIAL.
        wa_lym-lymphedema         = 'LYMPHEDEMA'.
        wa_lym-lymphedemaval = <fs_presc_pdf>-lymphedema.
        APPEND wa_lym TO it_lym.
        CLEAR : wa_lym.
      ENDIF.
      IF <fs_presc_pdf>-nutriscreen       IS NOT INITIAL.
        wa_nut-nutritionalscreen         = 'NUTRITIONAL SCREEN'.
        wa_nut-nutritionalscreenval = <fs_presc_pdf>-nutriscreen.
        APPEND wa_nut TO it_nut.
        CLEAR : wa_nut.
      ENDIF.

*      IF <fs_presc_pdf>-cns IS NOT INITIAL.
*        wa_xml_presc-cnstxt = 'CNS :'.
      wa_xml_presc-cnsvalue = <fs_presc_pdf>-cns.
*      ENDIF.
*      IF <fs_presc_pdf>-cvs IS NOT INITIAL.
*        wa_xml_presc-cvstxt = 'CVS :'.
      wa_xml_presc-cvs = <fs_presc_pdf>-cvs.
*      ENDIF.
*      IF <fs_presc_pdf>-others IS NOT INITIAL.
*        wa_xml_presc-otherstxt = 'OTHERS :'.
      wa_xml_presc-others = <fs_presc_pdf>-others.
*      ENDIF.
*      IF <fs_presc_pdf>-perabdomen IS NOT INITIAL.
*        wa_xml_presc-per_abdtxt = 'PER ABDOMEN :'.
      wa_xml_presc-per_abdo = <fs_presc_pdf>-perabdomen.
*      ENDIF.
*      IF <fs_presc_pdf>-obggynae IS NOT INITIAL.
*        wa_xml_presc-obgtxt = 'OBG / GYNAE :'.
      wa_xml_presc-obg = <fs_presc_pdf>-obggynae.
*      ENDIF.
*      IF <fs_presc_pdf>-respiratory IS NOT INITIAL.
*        wa_xml_presc-resp_systxt = 'RESPIRATORY SYSTEM'.
      wa_xml_presc-resp_sys = <fs_presc_pdf>-respiratory.
*      ENDIF.
*      IF <fs_presc_pdf>-diagnosis IS NOT INITIAL.
*        wa_xml_presc-diosistxt = 'DIAGNOSIS'.
      wa_xml_presc-diosis = <fs_presc_pdf>-diagnosis.
*      ENDIF.
*      IF <fs_presc_pdf>-maternal IS NOT INITIAL.
*        wa_xml_presc-maternaltxt     = 'MATERNAL NUTRITION ADVICE :'.
      wa_xml_presc-maternal = <fs_presc_pdf>-maternal.
*      ENDIF.

*      CONCATENATE sys_exm1 sys_exm5 sys_exm2 sys_exm6 sys_exm3 sys_exm7 sys_exm4 sys_exm8 INTO wa_xml_presc-system_exam SEPARATED BY l_lf.
      SORT : it_med_pdf BY slno ASCENDING.
      DATA(note_flag) = 1.
      LOOP AT it_med_pdf ASSIGNING FIELD-SYMBOL(<fs_med_pdf>).
        wa_medtxt-medictext  = 'MEDICATIONS:'.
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
      APPEND wa_medtxt TO it_medtxt.
      SORT : it_ser_pdf BY slno ASCENDING.
      LOOP AT it_ser_pdf ASSIGNING FIELD-SYMBOL(<fs_ser_pdf>).
        wa_invitem-inv_sugg = <fs_ser_pdf>-ser_pack.
        APPEND wa_invitem TO it_invitem.
        CLEAR : wa_invitem.
      ENDLOOP.
    ENDLOOP.
    wa_invtxt-inv_text = 'INVESTIGATION SUGGESTED :'.

    APPEND wa_invtxt TO it_invtxt.
    wa_medhead-med_head_name   = 'Medicine Name'.
    wa_medhead-med_head_rout   = 'Route'.
    wa_medhead-med_head_fre    = 'Dosage'.
    wa_medhead-med_head_valu   = 'Value'.
    wa_medhead-med_head_dur    = 'Duration'.
    wa_medhead-med_head_when   = 'When'.

    APPEND wa_medhead TO it_medhead.
    CLEAR: wa_medhead.

    MOVE-CORRESPONDING it_meditem TO wa_xml_presc-med_item.
    MOVE-CORRESPONDING it_medhead TO wa_xml_presc-med_head .
    MOVE-CORRESPONDING it_invtxt TO wa_xml_presc-inv_text.
    MOVE-CORRESPONDING it_invitem TO wa_xml_presc-inv_item.
    MOVE-CORRESPONDING it_medtxt TO wa_xml_presc-med_txt.
    MOVE-CORRESPONDING it_ode TO wa_xml_presc-o_row.
    MOVE-CORRESPONDING it_pal TO wa_xml_presc-p_row.
    MOVE-CORRESPONDING it_clu TO wa_xml_presc-c_row.
    MOVE-CORRESPONDING it_ict TO wa_xml_presc-i_row.
    MOVE-CORRESPONDING it_lym TO wa_xml_presc-l_row.
    MOVE-CORRESPONDING it_nut TO wa_xml_presc-n_row.
    MOVE-CORRESPONDING it_note TO wa_xml_presc-note.



    DATA(lo_xml_conv2) = cl_sxml_string_writer=>create( type = if_sxml=>co_xt_xml10 ).
    CALL TRANSFORMATION ztrans_opd_doc_presc SOURCE root = wa_xml_presc  RESULT XML lo_xml_conv2.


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
        LOOP AT cookies ASSIGNING FIELD-SYMBOL(<fs_cookies>).
          lo_web_http_client->get_http_request(  )->set_cookie( i_name = <fs_cookies>-name i_path = <fs_cookies>-path i_value = <fs_cookies>-value
                                                         i_domain = <fs_cookies>-domain i_expires = <fs_cookies>-expires i_secure = <fs_cookies>-secure ).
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
             cl_http_destination_provider=>create_by_url( 'https://adsrestapi-formsprocessing.cfapps.us10.hana.ondemand.com/v1/forms/ZOPD_DOC_PRESC' ).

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
        DATA(lo_web_http_response2) = lo_web_http_client2->execute( if_web_http_client=>get ).
        DATA(lv_response2) = lo_web_http_response2->get_text( ).


        DATA lr_data_ser TYPE REF TO data.
        lr_data_ser = /ui2/cl_json=>generate(
          json = lv_response2
          pretty_name = /ui2/cl_json=>pretty_mode-camel_case
        ).
        IF lr_data_ser IS BOUND.
          ASSIGN lr_data_ser->* TO FIELD-SYMBOL(<data3>).
          __json2abap(
            EXPORTING
              ir_input_data = <data3>
            CHANGING
              cr_abap_data = rs_form_presc
          ).

        ENDIF.
      CATCH cx_http_dest_provider_error cx_web_http_client_error cx_web_message_error.
        "error handling
    ENDTRY.


    TRY.
        "create http destination by url; API endpoint for API sandbox
        IF lv_location = 'KOLKATA'.
          DATA(lo_http_destination3) =
               cl_http_destination_provider=>create_by_url( 'https://adsrestapi-formsprocessing.cfapps.us10.hana.ondemand.com/v1/forms/ZOPD_DOC_PRESC/templates/ZOPD_DOC_PRESC' ).
        ELSEIF lv_location = 'SILIGURI'  .
          lo_http_destination3 =
                cl_http_destination_provider=>create_by_url( 'https://adsrestapi-formsprocessing.cfapps.us10.hana.ondemand.com/v1/forms/ZOPD_DOC_PRESC/templates/ZOPD_DOC_PRESC_SILIGURI' ).

        ENDIF.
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
            lo_web_http_request3->set_text( '{"changeNotAllowed":false,"embedFont":0,"formLocale":"en_US","printQueue":"PRINT_QUEUE","formType":"print","printNotAllowed":false,"taggedPdf":1,"xdpTemplate":"YY1_ZPHARMACY_SALE/YY1_ZPHARMACY_SALE"}' ).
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

    DATA lr_data4 TYPE REF TO data.
    lr_data4 = /ui2/cl_json=>generate(
      json = lv_response3
      pretty_name = /ui2/cl_json=>pretty_mode-camel_case
    ).
    IF lr_data4 IS BOUND.
      ASSIGN lr_data4->* TO FIELD-SYMBOL(<data4>).
      __json2abap(
          EXPORTING
            ir_input_data = <data4>
          CHANGING
            cr_abap_data = rs_template_presc
      ).
    ENDIF.





**********************************************************************

    DATA(ls_output) = lo_xml_conv2->get_output(  ).
**********************************************************************
    TRY.
*        cl_fp_ads_util=>render_4_pq(
*          EXPORTING
*            iv_locale       = 'en_US'
*            iv_pq_name      = 'PRINT_QUEUE'
*            iv_xml_data     = ls_output
*            iv_xdp_layout   = rs_template_presc-xdp_template
*            is_options      = VALUE #(
*              trace_level = 2 "Use 0 in production environment
*            )
*          IMPORTING
*            ev_trace_string = DATA(lv_trace)
*            ev_pdl          = DATA(lv_pdf)
*        ).
        cl_fp_ads_util=>render_pdf(

          EXPORTING
            iv_locale       = 'en_US'
*            iv_pq_name      = 'PRINT_QUEUE'
            iv_xml_data     = ls_output
            iv_xdp_layout   = rs_template_presc-xdp_template
            is_options      = VALUE #(
              trace_level = 4 "Use 0 in production environment
            )
          IMPORTING
            ev_trace_string = DATA(lv_trace)
            ev_pdf          = DATA(lv_pdf)
*            ev_pages        = DATA(lv_pages)

         ).



      CATCH cx_fp_ads_util INTO DATA(lx_fp_ads_util).
        DATA(pdf_err) = lx_fp_ads_util->get_longtext(  ).
        "handle exception
    ENDTRY.
    DATA lv_itemno TYPE n.
    lv_itemno += 1.
    <fs_presc_pdf>-attachment = lv_pdf.
    <fs_presc_pdf>-mimetype = 'APPLICATION/PDF'.

    CONCATENATE <fs_presc_pdf>-prescno <fs_presc_pdf>-patientname '.PDF' INTO <fs_presc_pdf>-filename.


    MODIFY ENTITY IN LOCAL MODE zhims_i_zopd_doc_presc
     UPDATE FIELDS ( attachment mimetype filename  )
         WITH CORRESPONDING #( it_presc_pdf )
    REPORTED DATA(report_pdf_clinic)
    FAILED DATA(failed_pdf_clinic)..



    CLEAR : lv_itemno.

  ENDMETHOD.

ENDCLASS.
