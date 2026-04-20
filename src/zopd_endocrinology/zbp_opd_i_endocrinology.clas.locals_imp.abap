CLASS lhc_zopd_i_endocrn_med DEFINITION INHERITING FROM cl_abap_behavior_handler.

  PRIVATE SECTION.

    METHODS mandatory_field_check FOR VALIDATE ON SAVE
      IMPORTING keys FOR zopd_i_endocrn_med~mandatory_field_check.

ENDCLASS.

CLASS lhc_zopd_i_endocrn_med IMPLEMENTATION.

  METHOD mandatory_field_check.
    DATA permission_request TYPE STRUCTURE FOR PERMISSIONS REQUEST zopd_i_endocrn_med.
    DATA reported_patient LIKE LINE OF reported-zopd_i_endocrn_med.
    DATA(description_permission_request) = CAST cl_abap_structdescr( cl_abap_typedescr=>describe_by_data_ref( REF #( permission_request-%field ) ) ).
    DATA(components_permission_request) = description_permission_request->get_components(  ).

    LOOP AT components_permission_request INTO DATA(component_permission_request).
      permission_request-%field-(component_permission_request-name) = if_abap_behv=>mk-on.
    ENDLOOP.

    " Get current field values
    READ ENTITIES OF zopd_i_endocrinology IN LOCAL MODE
    ENTITY zopd_i_endocrn_med
      ALL FIELDS
      WITH CORRESPONDING #( keys )
      RESULT DATA(entities).

    LOOP AT entities INTO DATA(entity).

      GET PERMISSIONS ONLY INSTANCE FEATURES ENTITY zopd_i_endocrn_med
                FROM VALUE #( ( %key = entity-%key  ) )
                REQUEST permission_request
                RESULT DATA(permission_result)
                FAILED DATA(failed_permission_result)
                REPORTED DATA(reported_permission_result).

      LOOP AT components_permission_request INTO component_permission_request.

        "permission result for instances (field ( features : instance ) MandFieldInstfeat;) is stored in an internal table.
        "So we have to retrieve the information for the current entity
        "whereas the global information (field ( mandatory ) MandFieldBdef;) is stored in a structure

        IF ( permission_result-instances[ KEY entity opdbill = entity-opdbill zuuid = entity-zuuid slno = entity-slno   ]-%field-(component_permission_request-name) = if_abap_behv=>fc-f-mandatory OR
             permission_result-global-%field-(component_permission_request-name) = if_abap_behv=>fc-f-mandatory ) AND
             entity-(component_permission_request-name) IS INITIAL.

          APPEND VALUE #( %tky = entity-%tky ) TO failed-zopd_i_endocrn_med.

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

          APPEND reported_patient  TO reported-zopd_i_endocrn_med.

        ENDIF.
      ENDLOOP.

    ENDLOOP.
  ENDMETHOD.

ENDCLASS.

CLASS lhc_zopd_i_endocrinology DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.

    METHODS get_instance_authorizations FOR INSTANCE AUTHORIZATION
      IMPORTING keys REQUEST requested_authorizations FOR zopd_i_endocrinology RESULT result.
    METHODS get_instance_features FOR INSTANCE FEATURES
      IMPORTING keys REQUEST requested_features FOR zopd_i_endocrinology RESULT result.
    METHODS endocri FOR MODIFY
      IMPORTING keys FOR ACTION zopd_i_endocrinology~endocri RESULT result.
    METHODS setpredefined_data FOR DETERMINE ON MODIFY
      IMPORTING keys FOR zopd_i_endocrinology~setpredefined_data.
    METHODS get_global_authorizations FOR GLOBAL AUTHORIZATION
      IMPORTING REQUEST requested_authorizations FOR zopd_i_endocrinology RESULT result.
    METHODS setdata FOR DETERMINE ON MODIFY
      IMPORTING keys FOR zopd_i_endocrinology~setdata.
    METHODS mandatory_field_check FOR VALIDATE ON SAVE
      IMPORTING keys FOR zopd_i_endocrinology~mandatory_field_check.
    METHODS earlynumbering_cba_med FOR NUMBERING
      IMPORTING entities FOR CREATE zopd_i_endocrinology\_med.

    METHODS:
      __json2abap
        IMPORTING
          ir_input_data TYPE data
        CHANGING
          cr_abap_data  TYPE data.

ENDCLASS.

CLASS lhc_zopd_i_endocrinology IMPLEMENTATION.

  METHOD get_instance_authorizations.
  ENDMETHOD.

  METHOD get_instance_features.

    READ ENTITIES OF zopd_i_endocrinology IN LOCAL MODE
  ENTITY zopd_i_endocrinology
  ALL  FIELDS
  WITH CORRESPONDING #( keys )
  RESULT DATA(lt_endocrinology).

    LOOP AT lt_endocrinology ASSIGNING FIELD-SYMBOL(<fs_endocrinology>).
      APPEND VALUE #( %tky = <fs_endocrinology>-%tky

*              %field-zpainscore = COND #( WHEN <fs_endocrinology>-zpainscrn = 'YES'
*                                   THEN if_abap_behv=>fc-f-mandatory
*                                   ELSE if_abap_behv=>fc-f-read_only )
              %field-ztreatextmlen = COND #( WHEN <fs_endocrinology>-ztreathosp = 'YES'
                                   THEN if_abap_behv=>fc-f-mandatory
                                   ELSE if_abap_behv=>fc-f-read_only )
              %field-patientname = COND #( WHEN <fs_endocrinology>-patientname IS NOT INITIAL
                                   THEN if_abap_behv=>fc-f-read_only
                                   ELSE if_abap_behv=>fc-f-mandatory )
              %field-patientid = COND #( WHEN <fs_endocrinology>-patientid IS NOT INITIAL
                                   THEN if_abap_behv=>fc-f-read_only
                                   ELSE if_abap_behv=>fc-f-mandatory )
              %field-gender = COND #( WHEN <fs_endocrinology>-gender IS NOT INITIAL
                                   THEN if_abap_behv=>fc-f-read_only
                                   ELSE if_abap_behv=>fc-f-mandatory )
              %field-zage = COND #( WHEN <fs_endocrinology>-zage IS NOT INITIAL
                                   THEN if_abap_behv=>fc-f-read_only
                                   ELSE if_abap_behv=>fc-f-mandatory )
              %field-zageunit = COND #( WHEN <fs_endocrinology>-zageunit IS NOT INITIAL
                                   THEN if_abap_behv=>fc-f-read_only
                                   ELSE if_abap_behv=>fc-f-mandatory )
              %field-payername = COND #( WHEN <fs_endocrinology>-payername IS NOT INITIAL
                                   THEN if_abap_behv=>fc-f-read_only
                                   ELSE if_abap_behv=>fc-f-mandatory )
              %field-zdate = COND #( WHEN <fs_endocrinology>-zdate IS NOT INITIAL
                                   THEN if_abap_behv=>fc-f-read_only
                                   ELSE if_abap_behv=>fc-f-mandatory )
              %field-doctorname = COND #( WHEN <fs_endocrinology>-doctorname IS NOT INITIAL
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
    WHERE appname = 'ENDOCRI'
    AND userid = @lv_user_bp
    INTO @DATA(ls_auth_seritem).

    READ ENTITIES OF zopd_i_endocrinology IN LOCAL MODE
    ENTITY zopd_i_endocrinology ALL FIELDS WITH
    CORRESPONDING #( keys ) RESULT DATA(lt_card).
    LOOP AT  lt_card INTO DATA(ls_card).

      APPEND VALUE #(
    %tky = ls_card-%tky



   %action-edit  = COND #( WHEN ls_auth_seritem-updateflag IS NOT INITIAL
                                   THEN if_abap_behv=>fc-o-enabled
                                   ELSE if_abap_behv=>fc-o-disabled )
    %action-endocri  = COND #( WHEN ls_card-%is_draft = if_abap_behv=>mk-off OR ls_auth_seritem-readflag IS NOT INITIAL
                                   THEN if_abap_behv=>fc-o-enabled
                                   ELSE if_abap_behv=>fc-o-disabled )
   %update = COND #(  WHEN ls_auth_seritem-updateflag IS NOT INITIAL
                                   THEN if_abap_behv=>fc-o-enabled
                                   ELSE if_abap_behv=>fc-o-disabled )
   %delete = COND #(  WHEN ls_auth_seritem-deleteflag IS NOT INITIAL
                                   THEN if_abap_behv=>fc-o-enabled
                                   ELSE if_abap_behv=>fc-o-disabled )
    ) TO result.

    ENDLOOP.

  ENDMETHOD.

  METHOD endocri.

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

    TYPES: BEGIN OF ty_tm,
             tm_nrm   TYPE c LENGTH 3,
             tm_abnrm TYPE c LENGTH 3,
           END OF ty_tm.

    TYPES : BEGIN OF ty_nthn,
              nthn_nrm   TYPE c LENGTH 3,
              nthn_abnrm TYPE c LENGTH 3,
            END OF ty_nthn.
    TYPES: BEGIN OF ty_nean,
             nean_nrm   TYPE c LENGTH 3,
             nean_abnrm TYPE c LENGTH 3,
           END OF ty_nean.
    TYPES: BEGIN OF ty_oeeactm,
             oeeactm_nrm   TYPE c LENGTH 3,
             oeeactm_abnrm TYPE c LENGTH 3,
           END OF ty_oeeactm.

    TYPES : BEGIN OF ty_aoh,
              aoh_nrm   TYPE c LENGTH 3,
              aoh_abnrm TYPE c LENGTH 3,
            END OF ty_aoh.

    TYPES: BEGIN OF ty_inmst,
             inmst_nrm   TYPE c LENGTH 3,
             inmst_abnrm TYPE c LENGTH 3,
           END OF ty_inmst.
    TYPES: BEGIN OF ty_iltg,
             iltg_nrm   TYPE c LENGTH 3,
             iltg_abnrm TYPE c LENGTH 3,
           END OF ty_iltg.
    TYPES: BEGIN OF ty_eoo,
             eoo_nrm   TYPE c LENGTH 3,
             eoo_abnrm TYPE c LENGTH 3,
           END OF ty_eoo.
    TYPES: BEGIN OF ty_iob,
             iob_nrm   TYPE c LENGTH 3,
             iob_abnrm TYPE c LENGTH 3,
           END OF ty_iob.

    TYPES : BEGIN OF ty_pobaa,
              pobaa_nrm   TYPE c LENGTH 3,
              pobaa_abnrm TYPE c LENGTH 3,
            END OF ty_pobaa.
    TYPES: BEGIN OF ty_iocl,
             iocl_nrm   TYPE c LENGTH 3,
             iocl_abnrm TYPE c LENGTH 3,
           END OF ty_iocl.

    TYPES: BEGIN OF ty_eopai,
             eopai_nrm   TYPE c LENGTH 3,
             eopai_abnrm TYPE c LENGTH 3,
           END OF ty_eopai.
    TYPES: BEGIN OF ty_oeodps,
             oeodps_nrm   TYPE c LENGTH 3,
             oeodps_abnrm TYPE c LENGTH 3,
           END OF ty_oeodps.
    TYPES: BEGIN OF ty_nre,
             nre_nrm   TYPE c LENGTH 3,
             nre_abnrm TYPE c LENGTH 3,
           END OF ty_nre.
    TYPES: BEGIN OF ty_coa,
             coa_nrm   TYPE c LENGTH 3,
             coa_abnrm TYPE c LENGTH 3,
           END OF ty_coa.
    TYPES: BEGIN OF ty_cop,
             cop_nrm   TYPE c LENGTH 3,
             cop_abnrm TYPE c LENGTH 3,
           END OF ty_cop.
    TYPES: BEGIN OF ty_poc,
             poc_nrm   TYPE c LENGTH 3,
             poc_abnrm TYPE c LENGTH 3,
           END OF ty_poc.
    TYPES: BEGIN OF ty_ngas,
             ngas_nrm   TYPE c LENGTH 3,
             ngas_abnrm TYPE c LENGTH 3,
           END OF ty_ngas.
    TYPES: BEGIN OF ty_dcoc,
             dcoc_nrm   TYPE c LENGTH 3,
             dcoc_abnrm TYPE c LENGTH 3,
           END OF ty_dcoc.
    TYPES: BEGIN OF ty_rom,
             rom_nrm   TYPE c LENGTH 3,
             rom_abnrm TYPE c LENGTH 3,
           END OF ty_rom.
    TYPES : BEGIN OF ty_poh,
              poh_nrm   TYPE c LENGTH 3,
              poh_abnrm TYPE c LENGTH 3,
            END OF ty_poh.
    TYPES: BEGIN OF ty_ahwnasm,
             ahwnasm_nrm   TYPE c LENGTH 3,
             ahwnasm_abnrm TYPE c LENGTH 3,
           END OF ty_ahwnasm.
    TYPES: BEGIN OF ty_ca,
             ca_nrm   TYPE c LENGTH 3,
             ca_abnrm TYPE c LENGTH 3,
           END OF ty_ca.
    TYPES: BEGIN OF ty_aba,
             aba_nrm   TYPE c LENGTH 3,
             aba_abnrm TYPE c LENGTH 3,
           END OF ty_aba.
    TYPES: BEGIN OF ty_fa,
             fa_nrm   TYPE c LENGTH 3,
             fa_abnrm TYPE c LENGTH 3,
           END OF ty_fa.

    TYPES: BEGIN OF ty_pp,
             pp_nrm   TYPE c LENGTH 3,
             pp_abnrm TYPE c LENGTH 3,
           END OF ty_pp.

    TYPES: BEGIN OF ty_efeav,
             efeav_nrm   TYPE c LENGTH 3,
             efeav_abnrm TYPE c LENGTH 3,
           END OF ty_efeav.
    TYPES: BEGIN OF ty_apa,
             apa_nrm   TYPE c LENGTH 3,
             apa_abnrm TYPE c LENGTH 3,
           END OF ty_apa.
    TYPES: BEGIN OF ty_aao,
             aao_nrm   TYPE c LENGTH 3,
             aao_abnrm TYPE c LENGTH 3,
           END OF ty_aao.
    TYPES: BEGIN OF ty_iji,
             iji_nrm   TYPE c LENGTH 3,
             iji_abnrm TYPE c LENGTH 3,
           END OF ty_iji.
    TYPES: BEGIN OF ty_mi,
             mi_nrm   TYPE c LENGTH 3,
             mi_abnrm TYPE c LENGTH 3,
           END OF ty_mi.
    TYPES: BEGIN OF ty_abswnm,
             abswnm_nrm   TYPE c LENGTH 3,
             abswnm_abnrm TYPE c LENGTH 3,
           END OF ty_abswnm.
    TYPES: BEGIN OF ty_nh,
             nh_nrm   TYPE c LENGTH 3,
             nh_abnrm TYPE c LENGTH 3,
           END OF ty_nh.
    TYPES: BEGIN OF ty_eolas,
             eolas_nrm   TYPE c LENGTH 3,
             eolas_abnrm TYPE c LENGTH 3,
           END OF ty_eolas.

    TYPES: BEGIN OF ty_eaprist,
             eaprist_nrm   TYPE c LENGTH 3,
             eaprist_abnrm TYPE c LENGTH 3,
           END OF ty_eaprist.
    TYPES: BEGIN OF ty_ossobtwi,
             ossobtwi_nrm   TYPE c LENGTH 3,
             ossobtwi_abnrm TYPE c LENGTH 3,
           END OF ty_ossobtwi.

    TYPES: BEGIN OF ty_cni,
             cni_nrm   TYPE c LENGTH 3,
             cni_abnrm TYPE c LENGTH 3,
           END OF ty_cni.
    TYPES: BEGIN OF ty_nsd,
             nsd_nrm   TYPE c LENGTH 3,
             nsd_abnrm TYPE c LENGTH 3,
           END OF ty_nsd.
    TYPES: BEGIN OF ty_dtris,
             dtris_nrm   TYPE c LENGTH 3,
             dtris_abnrm TYPE c LENGTH 3,
           END OF ty_dtris.
    TYPES: BEGIN OF ty_rul,
             rul_nrm   TYPE c LENGTH 3,
             rul_abnrm TYPE c LENGTH 3,
           END OF ty_rul.
    TYPES: BEGIN OF ty_ntt,
             ntt_nrm   TYPE c LENGTH 3,
             ntt_abnrm TYPE c LENGTH 3,
           END OF ty_ntt.

    TYPES: BEGIN OF ty_medicine,
             medicine_name TYPE c LENGTH 255,
             route         TYPE c LENGTH 15,
             dosage        TYPE c LENGTH 20,
             value         TYPE c LENGTH 3,
             duration      TYPE c LENGTH 10,
             when          TYPE c LENGTH 20,
           END OF ty_medicine.
    TYPES : BEGIN OF ty_note,
              notetxt   TYPE c LENGTH 20,
              notevalue TYPE c LENGTH 1000,
            END OF ty_note.

    TYPES: BEGIN OF ty_neck_abnrmfnd,
             neck_abnrmfnd TYPE string,
           END OF ty_neck_abnrmfnd.
    TYPES: BEGIN OF ty_ears_abnrmfnd,
             ears_abnrmfnd TYPE string,
           END OF ty_ears_abnrmfnd.

    TYPES: BEGIN OF ty_chest_abnrmfnd,
             chest_abnrmfnd TYPE string,
           END OF ty_chest_abnrmfnd.

    TYPES: BEGIN OF ty_eyes_abnrmfnd,
             eyes_abnrmfnd TYPE string,
           END OF ty_eyes_abnrmfnd.

    TYPES: BEGIN OF ty_resp_abnrmfnd,
             resp_abnrmfnd TYPE string,
           END OF ty_resp_abnrmfnd.

    TYPES: BEGIN OF ty_muscu_abnrmfnd,
             muscu_abnrmfnd TYPE string,
           END OF ty_muscu_abnrmfnd.

    TYPES: BEGIN OF ty_card_abnrmfnd,
             card_abnrmfnd TYPE string,
           END OF ty_card_abnrmfnd.

    TYPES: BEGIN OF ty_psy_abnrmfnd,
             psy_abnrmfnd TYPE string,
           END OF ty_psy_abnrmfnd.

    TYPES: BEGIN OF ty_gas_abnrmfnd,
             gas_abnrmfnd TYPE string,
           END OF ty_gas_abnrmfnd.

    TYPES: BEGIN OF ty_neu_abnrmfnd,
             neu_abnrmfnd TYPE string,
           END OF ty_neu_abnrmfnd.

    TYPES: BEGIN OF ty_skin_abnrmfnd,
             skin_abnrmfnd TYPE string,
           END OF ty_skin_abnrmfnd.

*DATA:
*      it_neck_abnrmfnd TYPE STANDARD TABLE OF ty_neck_abnrmfnd,
*      wa_neck_abnrmfnd TYPE ty_neck_abnrmfnd,
*      it_ears_abnrmfnd TYPE STANDARD TABLE OF ty_ears_abnrmfnd,
*      wa_ears_abnrmfnd TYPE ty_ears_abnrmfnd,
*      it_chest_abnrmfnd TYPE STANDARD TABLE OF ty_chest_abnrmfnd,
*      wa_chest_abnrmfnd TYPE ty_chest_abnrmfnd,
*      it_eyes_abnrmfnd TYPE STANDARD TABLE OF ty_eyes_abnrmfnd,
*      wa_eyes_abnrmfnd TYPE ty_eyes_abnrmfnd,
*      it_resp_abnrmfnd TYPE STANDARD TABLE OF ty_resp_abnrmfnd,
*      wa_resp_abnrmfnd TYPE ty_resp_abnrmfnd,
*      it_muscu_abnrmfnd TYPE STANDARD TABLE OF ty_muscu_abnrmfnd,
*      wa_muscu_abnrmfnd TYPE ty_muscu_abnrmfnd,
*      it_card_abnrmfnd TYPE STANDARD TABLE OF ty_card_abnrmfnd,
*      wa_card_abnrmfnd TYPE ty_card_abnrmfnd,
*      it_psy_abnrmfnd TYPE STANDARD TABLE OF ty_psy_abnrmfnd,
*      wa_psy_abnrmfnd TYPE ty_psy_abnrmfnd,
*      it_gas_abnrmfnd TYPE STANDARD TABLE OF ty_gas_abnrmfnd,
*      wa_gas_abnrmfnd TYPE ty_gas_abnrmfnd,
*      it_neu_abnrmfnd TYPE STANDARD TABLE OF ty_neu_abnrmfnd,
*      wa_neu_abnrmfnd TYPE ty_neu_abnrmfnd,
*      it_skin_abnrmfnd TYPE STANDARD TABLE OF ty_skin_abnrmfnd,
*      wa_skin_abnrmfnd TYPE ty_skin_abnrmfnd.

*    DATA:
*          neck_abnrmfnd  TYPE STANDARD TABLE OF ty_neck_abnrmfnd WITH NON-UNIQUE DEFAULT KEY,
*          ears_abnrmfnd  TYPE STANDARD TABLE OF ty_ears_abnrmfnd WITH NON-UNIQUE DEFAULT KEY,
*          chest_abnrmfnd TYPE STANDARD TABLE OF ty_chest_abnrmfnd WITH NON-UNIQUE DEFAULT KEY,
*          eyes_abnrmfnd  TYPE STANDARD TABLE OF ty_eyes_abnrmfnd WITH NON-UNIQUE DEFAULT KEY,
*          resp_abnrmfnd  TYPE STANDARD TABLE OF ty_resp_abnrmfnd WITH NON-UNIQUE DEFAULT KEY,
*          muscu_abnrmfnd TYPE STANDARD TABLE OF ty_muscu_abnrmfnd WITH NON-UNIQUE DEFAULT KEY,
*          card_abnrmfnd  TYPE STANDARD TABLE OF ty_card_abnrmfnd WITH NON-UNIQUE DEFAULT KEY,
*          psy_abnrmfnd   TYPE STANDARD TABLE OF ty_psy_abnrmfnd WITH NON-UNIQUE DEFAULT KEY,
*          gas_abnrmfnd   TYPE STANDARD TABLE OF ty_gas_abnrmfnd WITH NON-UNIQUE DEFAULT KEY,
*          neu_abnrmfnd   TYPE STANDARD TABLE OF ty_neu_abnrmfnd WITH NON-UNIQUE DEFAULT KEY,
*          skin_abnrmfnd  TYPE STANDARD TABLE OF ty_skin_abnrmfnd WITH NON-UNIQUE DEFAULT KEY.


    DATA: it_tm             TYPE STANDARD TABLE OF ty_tm,
          wa_tm             TYPE ty_tm,
          it_nthn           TYPE STANDARD TABLE OF ty_nthn,
          wa_nthn           TYPE ty_nthn,
          it_nean           TYPE STANDARD TABLE OF ty_nean,
          wa_nean           TYPE ty_nean,
          it_oeeactm        TYPE STANDARD TABLE OF ty_oeeactm,
          wa_oeeactm        TYPE ty_oeeactm,
          it_aoh            TYPE STANDARD TABLE OF ty_aoh,
          wa_aoh            TYPE ty_aoh,
          it_inmst          TYPE STANDARD TABLE OF ty_inmst,
          wa_inmst          TYPE ty_inmst,
          it_iltg           TYPE STANDARD TABLE OF ty_iltg,
          wa_iltg           TYPE ty_iltg,
          it_eoo            TYPE STANDARD TABLE OF ty_eoo,
          wa_eoo            TYPE ty_eoo,
          it_iob            TYPE STANDARD TABLE OF ty_iob,
          wa_iob            TYPE ty_iob,
          it_pobaa          TYPE STANDARD TABLE OF ty_pobaa,
          wa_pobaa          TYPE ty_pobaa,
          it_iocl           TYPE STANDARD TABLE OF ty_iocl,
          wa_iocl           TYPE ty_iocl,
          it_eopai          TYPE STANDARD TABLE OF ty_eopai,
          wa_eopai          TYPE ty_eopai,
          it_oeodps         TYPE STANDARD TABLE OF ty_oeodps,
          wa_oeodps         TYPE ty_oeodps,
          it_nre            TYPE STANDARD TABLE OF ty_nre,
          wa_nre            TYPE ty_nre,
          it_coa            TYPE STANDARD TABLE OF ty_coa,
          wa_coa            TYPE ty_coa,
          it_cop            TYPE STANDARD TABLE OF ty_cop,
          wa_cop            TYPE ty_cop,
          it_poc            TYPE STANDARD TABLE OF ty_poc,
          wa_poc            TYPE ty_poc,
          it_ngas           TYPE STANDARD TABLE OF ty_ngas,
          wa_ngas           TYPE ty_ngas,
          it_dcoc           TYPE STANDARD TABLE OF ty_dcoc,
          wa_dcoc           TYPE ty_dcoc,
          it_rom            TYPE STANDARD TABLE OF ty_rom,
          wa_rom            TYPE ty_rom,
          it_poh            TYPE STANDARD TABLE OF ty_poh,
          wa_poh            TYPE ty_poh,
          it_ahwnasm        TYPE STANDARD TABLE OF ty_ahwnasm,
          wa_ahwnasm        TYPE ty_ahwnasm,
          it_ca             TYPE STANDARD TABLE OF ty_ca,
          wa_ca             TYPE ty_ca,
          it_aba            TYPE STANDARD TABLE OF ty_aba,
          wa_aba            TYPE ty_aba,
          it_fa             TYPE STANDARD TABLE OF ty_fa,
          wa_fa             TYPE ty_fa,
          it_pp             TYPE STANDARD TABLE OF ty_pp,
          wa_pp             TYPE ty_pp,
          it_efeav          TYPE STANDARD TABLE OF ty_efeav,
          wa_efeav          TYPE ty_efeav,
          it_apa            TYPE STANDARD TABLE OF ty_apa,
          wa_apa            TYPE ty_apa,
          it_aao            TYPE STANDARD TABLE OF ty_aao,
          wa_aao            TYPE ty_aao,
          it_iji            TYPE STANDARD TABLE OF ty_iji,
          wa_iji            TYPE ty_iji,
          it_mi             TYPE STANDARD TABLE OF ty_mi,
          wa_mi             TYPE ty_mi,
          it_abswnm         TYPE STANDARD TABLE OF ty_abswnm,
          wa_abswnm         TYPE ty_abswnm,
          it_nh             TYPE STANDARD TABLE OF ty_nh,
          wa_nh             TYPE ty_nh,
          it_eolas          TYPE STANDARD TABLE OF ty_eolas,
          wa_eolas          TYPE ty_eolas,
          it_eaprist        TYPE STANDARD TABLE OF ty_eaprist,
          wa_eaprist        TYPE ty_eaprist,
          it_ossobtwi       TYPE STANDARD TABLE OF ty_ossobtwi,
          wa_ossobtwi       TYPE ty_ossobtwi,
          it_cni            TYPE STANDARD TABLE OF ty_cni,
          wa_cni            TYPE ty_cni,
          it_nsd            TYPE STANDARD TABLE OF ty_nsd,
          wa_nsd            TYPE ty_nsd,
          it_dtris          TYPE STANDARD TABLE OF ty_dtris,
          wa_dtris          TYPE ty_dtris,
          it_rul            TYPE STANDARD TABLE OF ty_rul,
          wa_rul            TYPE ty_rul,
          it_ntt            TYPE STANDARD TABLE OF ty_ntt,
          wa_ntt            TYPE ty_ntt,
          it_neck_abnrmfnd  TYPE STANDARD TABLE OF ty_neck_abnrmfnd,
          wa_neck_abnrmfnd  TYPE ty_neck_abnrmfnd,
          it_ears_abnrmfnd  TYPE STANDARD TABLE OF ty_ears_abnrmfnd,
          wa_ears_abnrmfnd  TYPE ty_ears_abnrmfnd,
          it_chest_abnrmfnd TYPE STANDARD TABLE OF ty_chest_abnrmfnd,
          wa_chest_abnrmfnd TYPE ty_chest_abnrmfnd,
          it_eyes_abnrmfnd  TYPE STANDARD TABLE OF ty_eyes_abnrmfnd,
          wa_eyes_abnrmfnd  TYPE ty_eyes_abnrmfnd,
          it_resp_abnrmfnd  TYPE STANDARD TABLE OF ty_resp_abnrmfnd,
          wa_resp_abnrmfnd  TYPE ty_resp_abnrmfnd,
          it_muscu_abnrmfnd TYPE STANDARD TABLE OF ty_muscu_abnrmfnd,
          wa_muscu_abnrmfnd TYPE ty_muscu_abnrmfnd,
          it_card_abnrmfnd  TYPE STANDARD TABLE OF ty_card_abnrmfnd,
          wa_card_abnrmfnd  TYPE ty_card_abnrmfnd,
          it_psy_abnrmfnd   TYPE STANDARD TABLE OF ty_psy_abnrmfnd,
          wa_psy_abnrmfnd   TYPE ty_psy_abnrmfnd,
          it_gas_abnrmfnd   TYPE STANDARD TABLE OF ty_gas_abnrmfnd,
          wa_gas_abnrmfnd   TYPE ty_gas_abnrmfnd,
          it_neu_abnrmfnd   TYPE STANDARD TABLE OF ty_neu_abnrmfnd,
          wa_neu_abnrmfnd   TYPE ty_neu_abnrmfnd,
          it_skin_abnrmfnd  TYPE STANDARD TABLE OF ty_skin_abnrmfnd,
          wa_skin_abnrmfnd  TYPE ty_skin_abnrmfnd,
          it_medicine       TYPE STANDARD TABLE OF ty_medicine,
          wa_medicine       TYPE ty_medicine.
    DATA: wa_note TYPE ty_note,
          it_note TYPE TABLE OF ty_note.
    TYPES: BEGIN OF ty_endocri,
             opd_bill          TYPE zopd_no,
             patname           TYPE string,
             uhid              TYPE zpatient_id,
             gender            TYPE zgender,
             pat_age           TYPE c LENGTH 40,
             payername         TYPE c LENGTH 100,
             doc_name          TYPE zext_doctor,
             bill_date         TYPE datum,
             vist_date         TYPE datum,
             chief_comp        TYPE c LENGTH 1000,
             his_prest_illness TYPE c LENGTH 1000,
             nopain            TYPE  c LENGTH 1,
             pain              TYPE c LENGTH 1,
             pain_score        TYPE zpain_score,
             pmd_no            TYPE c LENGTH 1,
             pmd_yes           TYPE c LENGTH 1,
             past_medi         TYPE c LENGTH 1000,
             family_hist       TYPE c LENGTH 1000,
             social_hist       TYPE c LENGTH 1000,
             current_medi      TYPE c LENGTH 1000,
             sitting_blood     TYPE zphy_sbp,
             supine_blood      TYPE zphy_sbp,
             pulse_rate        TYPE zphy_sbp,
             respiration       TYPE  zphy_sbp,
             temperature       TYPE zphy_sbp,
             height            TYPE zphy_sbp,
             weight            TYPE zphy_sbp,
             rhythm            TYPE zphy_sbp,
             bmi               TYPE zphy_sbp,
             wc                TYPE zphy_sbp,
             phynote           TYPE c LENGTH 1000,
             development       TYPE zgap_deve,
             nutrition         TYPE zgap_deve,
             others            TYPE zgap_deve,
*             neck_abnrmfnd     TYPE zcard_abnrm_fnd,
*             ears_abnrmfnd     TYPE zcard_abnrm_fnd,
*             chest_abnrmfnd    TYPE zcard_abnrm_fnd,
*             eyes_abnrmfnd     TYPE zcard_abnrm_fnd,
*             resp_abnrmfnd     TYPE zcard_abnrm_fnd,
*             muscu_abnrmfnd    TYPE zcard_abnrm_fnd,
*             card_abnrmfnd     TYPE zcard_abnrm_fnd,
*             psy_abnrmfnd      TYPE zcard_abnrm_fnd,
*             gas_abnrmfnd      TYPE zcard_abnrm_fnd,
*             neu_abnrmfnd      TYPE zcard_abnrm_fnd,
*             skin_abnrmfnd     TYPE zcard_abnrm_fnd,
             pdfd              TYPE c LENGTH 1000,
             inv_plan          TYPE c LENGTH 1000,
             medi_adv          TYPE c LENGTH 1000,
             hr_yes            TYPE c LENGTH 1,
             hr_no             TYPE c LENGTH 1,
             remarks           TYPE c LENGTH 1000,
             if_other          TYPE c LENGTH 1000,
             flw_date          TYPE datum,
             elos              TYPE  c LENGTH 1000,
             signature         TYPE zattach,
             curr_date         TYPE datum,
             curr_time         TYPE uzeit,
             doctor_name       TYPE c LENGTH 120,
             degree            TYPE c LENGTH 120,
             registration      TYPE c LENGTH 120,
             tm                TYPE STANDARD TABLE OF ty_tm WITH NON-UNIQUE DEFAULT KEY,
             nthn              TYPE STANDARD TABLE OF ty_nthn WITH NON-UNIQUE DEFAULT KEY,
             nean              TYPE STANDARD TABLE OF ty_nean WITH NON-UNIQUE DEFAULT KEY,
             oeeactm           TYPE STANDARD TABLE OF ty_oeeactm WITH NON-UNIQUE DEFAULT KEY,
             aoh               TYPE STANDARD TABLE OF ty_aoh WITH NON-UNIQUE DEFAULT KEY,
             inmst             TYPE STANDARD TABLE OF ty_inmst WITH NON-UNIQUE DEFAULT KEY,
             iltg              TYPE STANDARD TABLE OF ty_iltg WITH NON-UNIQUE DEFAULT KEY,
             eoo               TYPE STANDARD TABLE OF ty_eoo WITH NON-UNIQUE DEFAULT KEY,
             iob               TYPE STANDARD TABLE OF ty_iob WITH NON-UNIQUE DEFAULT KEY,
             pobaa             TYPE STANDARD TABLE OF ty_pobaa WITH NON-UNIQUE DEFAULT KEY,
             iocl              TYPE STANDARD TABLE OF ty_iocl WITH NON-UNIQUE DEFAULT KEY,
             eopai             TYPE STANDARD TABLE OF ty_eopai WITH NON-UNIQUE DEFAULT KEY,
             oeodps            TYPE STANDARD TABLE OF ty_oeodps WITH NON-UNIQUE DEFAULT KEY,
             nre               TYPE STANDARD TABLE OF ty_nre WITH NON-UNIQUE DEFAULT KEY,
             coa               TYPE STANDARD TABLE OF ty_coa WITH NON-UNIQUE DEFAULT KEY,
             cop               TYPE STANDARD TABLE OF ty_cop WITH NON-UNIQUE DEFAULT KEY,
             poc               TYPE STANDARD TABLE OF ty_poc WITH NON-UNIQUE DEFAULT KEY,
             ngas              TYPE STANDARD TABLE OF ty_ngas WITH NON-UNIQUE DEFAULT KEY,
             dcoc              TYPE STANDARD TABLE OF ty_dcoc WITH NON-UNIQUE DEFAULT KEY,
             rom               TYPE STANDARD TABLE OF ty_rom WITH NON-UNIQUE DEFAULT KEY,
             poh               TYPE STANDARD TABLE OF ty_poh WITH NON-UNIQUE DEFAULT KEY,
             ahwnasm           TYPE STANDARD TABLE OF ty_ahwnasm WITH NON-UNIQUE DEFAULT KEY,
             ca                TYPE STANDARD TABLE OF ty_ca WITH NON-UNIQUE DEFAULT KEY,
             aba               TYPE STANDARD TABLE OF ty_aba WITH NON-UNIQUE DEFAULT KEY,
             fa                TYPE STANDARD TABLE OF ty_fa WITH NON-UNIQUE DEFAULT KEY,
             pp                TYPE STANDARD TABLE OF ty_pp WITH NON-UNIQUE DEFAULT KEY,
             efeav             TYPE STANDARD TABLE OF ty_efeav WITH NON-UNIQUE DEFAULT KEY,
             apa               TYPE STANDARD TABLE OF ty_apa WITH NON-UNIQUE DEFAULT KEY,
             aao               TYPE STANDARD TABLE OF ty_aao WITH NON-UNIQUE DEFAULT KEY,
             iji               TYPE STANDARD TABLE OF ty_iji WITH NON-UNIQUE DEFAULT KEY,
             mi                TYPE STANDARD TABLE OF ty_mi WITH NON-UNIQUE DEFAULT KEY,
             abswnm            TYPE STANDARD TABLE OF ty_abswnm WITH NON-UNIQUE DEFAULT KEY,
             nh                TYPE STANDARD TABLE OF ty_nh WITH NON-UNIQUE DEFAULT KEY,
             eolas             TYPE STANDARD TABLE OF ty_eolas WITH NON-UNIQUE DEFAULT KEY,
             eaprist           TYPE STANDARD TABLE OF ty_eaprist WITH NON-UNIQUE DEFAULT KEY,
             ossobtwi          TYPE STANDARD TABLE OF ty_ossobtwi WITH NON-UNIQUE DEFAULT KEY,
             cni               TYPE STANDARD TABLE OF ty_cni WITH NON-UNIQUE DEFAULT KEY,
             nsd               TYPE STANDARD TABLE OF ty_nsd WITH NON-UNIQUE DEFAULT KEY,
             dtris             TYPE STANDARD TABLE OF ty_dtris WITH NON-UNIQUE DEFAULT KEY,
             rul               TYPE STANDARD TABLE OF ty_rul WITH NON-UNIQUE DEFAULT KEY,
             ntt               TYPE STANDARD TABLE OF ty_ntt WITH NON-UNIQUE DEFAULT KEY,
             neck_abnrmfnd     TYPE STANDARD TABLE OF ty_neck_abnrmfnd WITH NON-UNIQUE DEFAULT KEY,
             ears_abnrmfnd     TYPE STANDARD TABLE OF ty_ears_abnrmfnd WITH NON-UNIQUE DEFAULT KEY,
             chest_abnrmfnd    TYPE STANDARD TABLE OF ty_chest_abnrmfnd WITH NON-UNIQUE DEFAULT KEY,
             eyes_abnrmfnd     TYPE STANDARD TABLE OF ty_eyes_abnrmfnd WITH NON-UNIQUE DEFAULT KEY,
             resp_abnrmfnd     TYPE STANDARD TABLE OF ty_resp_abnrmfnd WITH NON-UNIQUE DEFAULT KEY,
             muscu_abnrmfnd    TYPE STANDARD TABLE OF ty_muscu_abnrmfnd WITH NON-UNIQUE DEFAULT KEY,
             card_abnrmfnd     TYPE STANDARD TABLE OF ty_card_abnrmfnd WITH NON-UNIQUE DEFAULT KEY,
             psy_abnrmfnd      TYPE STANDARD TABLE OF ty_psy_abnrmfnd WITH NON-UNIQUE DEFAULT KEY,
             gas_abnrmfnd      TYPE STANDARD TABLE OF ty_gas_abnrmfnd WITH NON-UNIQUE DEFAULT KEY,
             neu_abnrmfnd      TYPE STANDARD TABLE OF ty_neu_abnrmfnd WITH NON-UNIQUE DEFAULT KEY,
             skin_abnrmfnd     TYPE STANDARD TABLE OF ty_skin_abnrmfnd WITH NON-UNIQUE DEFAULT KEY,
             medicine          TYPE STANDARD TABLE OF ty_medicine WITH NON-UNIQUE DEFAULT KEY,
             note              TYPE STANDARD TABLE OF ty_note WITH NON-UNIQUE DEFAULT KEY,
             allergy           TYPE c LENGTH 1000,

           END OF ty_endocri.

    DATA: wa_final TYPE ty_endocri.

    DATA(sys_date) = cl_abap_context_info=>get_system_date( ).
    TRY.
        DATA(time_zone) = cl_abap_context_info=>get_user_time_zone( ).
      CATCH cx_abap_context_info_error.
        "handle exception
    ENDTRY.
    GET TIME STAMP FIELD DATA(systime).
    CONVERT TIME STAMP systime TIME ZONE time_zone INTO TIME DATA(systime_local).


    READ ENTITIES OF zopd_i_endocrinology IN LOCAL MODE
    ENTITY zopd_i_endocrinology
    ALL FIELDS
    WITH CORRESPONDING #(  keys )
    RESULT DATA(lt_endocri_pdf).

    READ ENTITIES OF zopd_i_endocrinology IN LOCAL MODE  "Added by Ajith
    ENTITY zopd_i_endocrinology BY \_med ALL FIELDS WITH
    CORRESPONDING #( keys )
    RESULT DATA(it_endocrinology_med).


    LOOP AT lt_endocri_pdf INTO DATA(wa_endocri).

      SELECT SINGLE *
               FROM zopd_endocrino
              WHERE zuuid EQ @wa_endocri-zuuid
               INTO @DATA(temp_endocri).

      IF sy-subrc EQ 0.

        wa_final-opd_bill         = wa_endocri-opdbill.
*        wa_final-patname          = wa_endocri-patientname.
        wa_final-uhid             = wa_endocri-patientid.
        wa_final-gender           = wa_endocri-gender.

        " Get patient details based on patient Id
        SELECT SINGLE *
                 FROM zpatient_reg
                WHERE customerid = @wa_endocri-patientid
                 INTO @DATA(wa_patient).

        DATA: e_months TYPE i,
              e_days   TYPE i,
              e_years  TYPE i,
              e_year   TYPE string,
              e_month  TYPE string,
              e_day    TYPE string.


        DATA(obj_class) = NEW zdate_to_age(  ).

        obj_class->date_to_age( EXPORTING
                                  i_from_date  = wa_patient-zdob
                                  i_to_date    = sys_date
                                IMPORTING
                                  e_age_years  = e_years
                                  e_age_months = e_months
                                  e_age_days   = e_days ).

        e_year  = e_years.
        e_month = e_months.
        e_day   = e_days.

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
        wa_final-payername        = wa_endocri-payername.

        SELECT SINGLE *
                 FROM zopd_bill
                WHERE opd_bill EQ @wa_endocri-opdbill
                 INTO @DATA(ls_opd_bill).


        SELECT SINGLE *
                 FROM zclinic_book
                WHERE opd_id EQ @wa_endocri-opdbill
                 INTO @DATA(ls_opd_it).

        wa_final-doc_name          = ls_opd_it-docname.
        wa_final-bill_date         = ls_opd_bill-zdate.
        wa_final-vist_date         = ls_opd_bill-zdate.
        wa_final-chief_comp        = wa_endocri-zchiefcomp.
        wa_final-his_prest_illness = wa_endocri-zhistprstill.
        wa_final-allergy           = wa_endocri-zallregypro.

        IF wa_endocri-zpainscrn EQ 'YES'.
          wa_final-nopain = '0'.
          wa_final-pain = '1'.
        ELSEIF wa_endocri-zpainscrn EQ 'NO'.
          wa_final-nopain = '1'.
          wa_final-pain = '0'.
        ENDIF.
        wa_final-pain_score       = wa_endocri-zpainscore.

        IF wa_endocri-zpainmngt EQ 'YES'.
          wa_final-pmd_yes = '1'.
          wa_final-pmd_no = '0'.
        ELSEIF wa_endocri-zpainmngt EQ 'NO'.
          wa_final-pmd_yes = '0'.
          wa_final-pmd_no = '1'.
        ENDIF.

        wa_final-past_medi                = wa_endocri-zpastmedhist.
        wa_final-family_hist              = wa_endocri-zfamilyhist.
        wa_final-social_hist              = wa_endocri-zsocialhist.
        wa_final-current_medi             = wa_endocri-zcurrmedi.
        wa_final-sitting_blood            = wa_endocri-zphysbp.
        wa_final-supine_blood             = wa_endocri-zphysubp.
        wa_final-pulse_rate               = wa_endocri-zphyprr.
        wa_final-respiration              = wa_endocri-zphyres.
        wa_final-temperature              = wa_endocri-zphytemp.
        wa_final-height                   = wa_endocri-zphyht.
        wa_final-weight                   = wa_endocri-zphywt.
        wa_final-rhythm                   = wa_endocri-zphyrhy.
        wa_final-bmi                      = wa_endocri-zphybmi.
        wa_final-wc                       = wa_endocri-zphywc.
        wa_final-phynote                  = wa_endocri-zphynote.
        wa_final-development              = wa_endocri-zgapdeve.
        wa_final-nutrition                = wa_endocri-zgapnutri.
        wa_final-others                   = wa_endocri-zgapothers.
        wa_neck_abnrmfnd-neck_abnrmfnd    = wa_endocri-zneckabnrm.
        wa_ears_abnrmfnd-ears_abnrmfnd    = wa_endocri-zearabnrm.
        wa_chest_abnrmfnd-chest_abnrmfnd  = wa_endocri-zchestabnrm.
        wa_eyes_abnrmfnd-eyes_abnrmfnd    = wa_endocri-zeyeabnrm.
        wa_resp_abnrmfnd-resp_abnrmfnd    = wa_endocri-zrespabnrm.
        wa_muscu_abnrmfnd-muscu_abnrmfnd  = wa_endocri-zmuscabnrm.
        wa_card_abnrmfnd-card_abnrmfnd    = wa_endocri-zcardioabnrm.
        wa_psy_abnrmfnd-psy_abnrmfnd      = wa_endocri-zpsyabnrm.
        wa_gas_abnrmfnd-gas_abnrmfnd      = wa_endocri-zgasabnrm.
        wa_neu_abnrmfnd-neu_abnrmfnd      = wa_endocri-zneuroabnrm.
        wa_skin_abnrmfnd-skin_abnrmfnd    = wa_endocri-zskinabnrm.
        wa_final-pdfd                     = wa_endocri-zprodia.
        wa_final-inv_plan                 = wa_endocri-ztreatinvpln.
        wa_final-medi_adv                 = wa_endocri-ztreatmlt.

        IF wa_endocri-ztreathosp EQ 'Yes'.
          wa_final-hr_no = '0'.
          wa_final-hr_yes = '1'.
        ELSEIF wa_endocri-ztreathosp EQ 'No'.
          wa_final-hr_no = '1'.
          wa_final-hr_yes = '0'.
        ENDIF.

        wa_final-remarks          = wa_endocri-remarks.
        wa_final-if_other         = wa_endocri-ifother.
        wa_final-flw_date         = wa_endocri-followdate.
        wa_final-elos             = wa_endocri-ztreatextmlen.
        wa_final-curr_date        = sys_date.
        wa_final-curr_time        = systime_local.


        SELECT SINGLE * FROM zdoctor_sign WHERE doctoruserid = @wa_endocri-zcreatedby INTO @DATA(user_details).

        SELECT SINGLE * FROM zvh_doctors WHERE doctorid = @user_details-doctorid
        INTO @DATA(doc_details).

        wa_final-doctor_name = doc_details-doctorname.
        wa_final-registration = doc_details-doctorreg.
        wa_final-degree = doc_details-doctordegree.

        wa_final-signature  = user_details-attachment.


        IF wa_endocri-ztenmas EQ 'YES'.
          wa_tm-tm_nrm = 'Yes'.
          wa_tm-tm_abnrm = 'No'.
        ELSEIF wa_endocri-ztenmas EQ 'NO'.
          wa_tm-tm_nrm = 'No'.
          wa_tm-tm_abnrm = 'Yes'.
        ENDIF.

        IF wa_endocri-znthon EQ 'YES'.
          wa_nthn-nthn_nrm = 'Yes'.
          wa_nthn-nthn_abnrm = 'No'.
        ELSEIF wa_endocri-znthon EQ 'NO'.
          wa_nthn-nthn_nrm = 'No'.
          wa_nthn-nthn_abnrm = 'Yes'.
        ENDIF.

        IF wa_endocri-znean EQ 'Yes'.

        ELSEIF wa_endocri-znean EQ 'NO'.

        ENDIF.

        IF wa_endocri-znean EQ 'YES'.
          wa_nean-nean_nrm = 'Yes'.
          wa_nean-nean_abnrm = 'No'.
        ELSEIF wa_endocri-znean EQ 'NO'.
          wa_nean-nean_nrm = 'No'.
          wa_nean-nean_abnrm = 'Yes'.
        ENDIF.

        IF wa_endocri-zoeeactm EQ 'YES'.
          wa_oeeactm-oeeactm_nrm = 'Yes'.
          wa_oeeactm-oeeactm_abnrm = 'No'.
        ELSEIF wa_endocri-zoeeactm EQ 'NO'.
          wa_oeeactm-oeeactm_nrm = 'Yes'.
          wa_oeeactm-oeeactm_abnrm = 'No'.

        ENDIF.

        IF wa_endocri-zaoh EQ 'YES'.
          wa_aoh-aoh_nrm = 'Yes'.
          wa_aoh-aoh_abnrm = 'No'.
        ELSEIF wa_endocri-zaoh EQ 'NO'.
          wa_aoh-aoh_nrm = 'No'.
          wa_aoh-aoh_abnrm = 'Yes'.
        ENDIF.

        IF wa_endocri-zionmsat EQ 'YES'.
          wa_inmst-inmst_nrm = 'Yes'.
          wa_inmst-inmst_abnrm = 'No'.
        ELSEIF wa_endocri-zionmsat EQ ' NO'.
          wa_inmst-inmst_nrm = 'No'.
          wa_inmst-inmst_abnrm = 'Yes'.
        ENDIF.

        IF wa_endocri-zioltag EQ 'YES'.
          wa_iltg-iltg_nrm = 'Yes'.
          wa_iltg-iltg_abnrm = 'No'.
        ELSEIF wa_endocri-zioltag EQ 'NO'.
          wa_iltg-iltg_nrm = 'No'.
          wa_iltg-iltg_abnrm = 'Yes'.
        ENDIF.

        IF wa_endocri-zeoo EQ 'YES'.
          wa_eoo-eoo_nrm = 'Yes'.
          wa_eoo-eoo_abnrm = 'No'.
        ELSEIF wa_endocri-zeoo EQ 'NO'.
          wa_eoo-eoo_nrm = 'No'.
          wa_eoo-eoo_abnrm = 'Yes'.
        ENDIF.

        IF wa_endocri-ziob EQ 'YES'.
          wa_iob-iob_nrm = 'Yes'.
          wa_iob-iob_abnrm = 'No'.
        ELSEIF wa_endocri-ziob EQ 'NO'.
          wa_iob-iob_nrm = 'No'.
          wa_iob-iob_abnrm = 'Yes'.
        ENDIF.

        IF wa_endocri-zpobaa EQ 'YES'.
          wa_pobaa-pobaa_nrm = 'Yes'.
          wa_pobaa-pobaa_abnrm = 'No'.
        ELSEIF wa_endocri-zpobaa EQ 'NO'.
          wa_pobaa-pobaa_nrm = 'No'.
          wa_pobaa-pobaa_abnrm = 'Yes'.
        ENDIF.

        IF wa_endocri-ziocal EQ 'YES'.
          wa_iocl-iocl_nrm = 'Yes'.
          wa_iocl-iocl_abnrm = 'No'.
        ELSEIF wa_endocri-ziocal EQ 'NO'.
          wa_iocl-iocl_nrm = 'No'.
          wa_iocl-iocl_abnrm = 'Yes'.
        ENDIF.

        IF wa_endocri-zeopai EQ 'YES'.
          wa_eopai-eopai_nrm = 'Yes'.
          wa_eopai-eopai_abnrm = 'No'.
        ELSEIF wa_endocri-zeopai EQ 'NO'.
          wa_eopai-eopai_nrm = 'No'.
          wa_eopai-eopai_abnrm = 'Yes'.
        ENDIF.

        IF wa_endocri-zoeoodaps EQ 'YES'.
          wa_oeodps-oeodps_nrm = 'Yes'.
          wa_oeodps-oeodps_abnrm = 'No'.
        ELSEIF wa_endocri-zoeoodaps EQ 'NO'.
          wa_oeodps-oeodps_nrm = 'No'.
          wa_oeodps-oeodps_abnrm = 'Yes'.
        ENDIF.

        IF wa_endocri-znre EQ 'YES'.
          wa_nre-nre_nrm = 'Yes'.
          wa_nre-nre_abnrm = 'No'.
        ELSEIF wa_endocri-znre EQ 'NO'.
          wa_nre-nre_nrm = 'No'.
          wa_nre-nre_abnrm = 'Yes'.
        ENDIF.

        IF wa_endocri-zcta EQ 'YES'.
          wa_coa-coa_nrm = 'Yes'.
          wa_coa-coa_abnrm = 'No'.
        ELSEIF wa_endocri-zcta EQ 'NO'.
          wa_coa-coa_nrm = 'No'.
          wa_coa-coa_abnrm = 'Yes'.
        ENDIF.

        IF wa_endocri-zctp EQ 'YES'.
          wa_cop-cop_nrm = 'Yes'.
          wa_cop-cop_abnrm = 'No'.
        ELSEIF wa_endocri-zctp EQ 'No'.
          wa_cop-cop_nrm = 'No'.
          wa_cop-cop_abnrm = 'Yes'.
        ENDIF.

        IF wa_endocri-zpoc EQ 'YES'.
          wa_poc-poc_nrm = 'YES'.
          wa_poc-poc_abnrm = 'No'.
        ELSEIF wa_endocri-zpoc EQ 'NO'.
          wa_poc-poc_nrm = 'No'.
          wa_poc-poc_abnrm = 'Yes'.
        ENDIF.

        IF wa_endocri-zngas EQ 'YES'.
          wa_ngas-ngas_nrm = 'Yes'.
          wa_ngas-ngas_abnrm = 'No'.
        ELSEIF wa_endocri-zngas EQ 'NO'.
          wa_ngas-ngas_nrm = 'No'.
          wa_ngas-ngas_abnrm = 'Yes'.
        ENDIF.

        IF wa_endocri-zdcoc EQ 'YES'.
          wa_dcoc-dcoc_nrm = 'Yes'.
          wa_dcoc-dcoc_abnrm = 'No'.
        ELSEIF wa_endocri-zdcoc EQ 'NO'.
          wa_dcoc-dcoc_nrm = 'No'.
          wa_dcoc-dcoc_abnrm = 'Yes'.
        ENDIF.

        IF wa_endocri-zrom EQ 'YES'.
          wa_rom-rom_nrm = 'Yes'.
          wa_rom-rom_abnrm = 'No'.
        ELSEIF wa_endocri-zrom EQ 'NO'.
          wa_rom-rom_nrm = 'No'.
          wa_rom-rom_abnrm = 'Yes'.
        ENDIF.

        IF wa_endocri-zpoh EQ 'YES'.
          wa_poh-poh_nrm = 'Yes'.
          wa_poh-poh_abnrm = 'No'.
        ELSEIF wa_endocri-zpoh EQ 'NO'.
          wa_poh-poh_nrm = 'No'.
          wa_poh-poh_abnrm = 'Yes'.
        ENDIF.

        IF wa_endocri-zaohwnoasam EQ 'YES'.
          wa_ahwnasm-ahwnasm_nrm = 'Yes'.
          wa_ahwnasm-ahwnasm_abnrm = 'No'.
        ELSEIF wa_endocri-zaohwnoasam EQ 'NO'.
          wa_ahwnasm-ahwnasm_nrm = 'No'.
          wa_ahwnasm-ahwnasm_abnrm = 'Yes'.
        ENDIF.

        IF wa_endocri-zca EQ 'YES'.
          wa_ca-ca_nrm = 'Yes'.
          wa_ca-ca_abnrm = 'No'.
        ELSEIF wa_endocri-zca EQ 'NO'.
          wa_ca-ca_nrm = 'No'.
          wa_ca-ca_abnrm = 'Yes'.

        ENDIF.

        IF wa_endocri-zaba EQ 'YES'.
          wa_aba-aba_nrm = 'Yes'.
          wa_aba-aba_abnrm = 'No'.
        ELSEIF wa_endocri-zaba EQ 'NO'.
          wa_aba-aba_nrm = 'No'.
          wa_aba-aba_abnrm = 'Yes'.
        ENDIF.

        IF wa_endocri-zfa EQ 'YES'.
          wa_fa-fa_nrm = 'Yes'.
          wa_fa-fa_abnrm = 'No'.
        ELSEIF wa_endocri-zfa EQ 'NO'.
          wa_fa-fa_nrm = 'No'.
          wa_fa-fa_abnrm = 'Yes'.
        ENDIF.

        IF wa_endocri-zpp EQ 'YES'.
          wa_pp-pp_nrm = 'Yes'.
          wa_pp-pp_abnrm = 'No'.
        ELSEIF wa_endocri-zpp EQ 'NO'.
          wa_pp-pp_nrm = 'No'.
          wa_pp-pp_abnrm = 'Yes'.
        ENDIF.

        IF wa_endocri-zeoeav EQ 'YES'.
          wa_efeav-efeav_nrm = 'Yes'.
          wa_efeav-efeav_abnrm = 'No'.
        ELSEIF wa_endocri-zeoeav EQ 'NO'.
          wa_efeav-efeav_nrm = 'No'.
          wa_efeav-efeav_abnrm = 'Yes'.
        ENDIF.

        IF wa_endocri-zappa EQ 'YES'.
          wa_apa-apa_nrm = 'Yes'.
          wa_apa-apa_abnrm = 'No'.
        ELSEIF wa_endocri-zappa EQ 'NO'.
          wa_apa-apa_nrm = 'No'.
          wa_apa-apa_abnrm = 'Yes'.
        ENDIF.

        IF wa_endocri-zaoo EQ 'YES'.
          wa_aao-aao_nrm = 'Yes'.
          wa_aao-aao_abnrm = 'No'.
        ELSEIF wa_endocri-zaoo EQ 'NO'.
          wa_aao-aao_nrm = 'No'.
          wa_aao-aao_abnrm = 'Yes'.
        ENDIF.


        IF wa_endocri-zijai EQ 'YES'.
          wa_iji-iji_nrm = 'Yes'.
          wa_iji-iji_abnrm = 'No'.
        ELSEIF wa_endocri-zijai EQ 'NO'.
          wa_iji-iji_nrm = 'No'.
          wa_iji-iji_abnrm = 'Yes'.
        ENDIF.

        IF wa_endocri-zmi EQ 'YES'.
          wa_mi-mi_nrm = 'Yes'.
          wa_mi-mi_abnrm = 'No'.
        ELSEIF wa_endocri-zmi EQ 'NO'.
          wa_mi-mi_nrm = 'No'.
          wa_mi-mi_abnrm = 'Yes'.
        ENDIF.

        IF wa_endocri-zaswnm EQ 'YES'.
          wa_abswnm-abswnm_nrm = 'Yes'.
          wa_abswnm-abswnm_abnrm = 'No'.
        ELSEIF wa_endocri-zaswnm EQ 'NO'.
          wa_abswnm-abswnm_nrm = 'No'.
          wa_abswnm-abswnm_abnrm = 'Yes'.
        ENDIF.

        IF wa_endocri-znoh EQ 'YES'.
          wa_nh-nh_nrm = 'Yes'.
          wa_nh-nh_abnrm = 'No'.
        ELSEIF wa_endocri-znoh EQ 'NO'.
          wa_nh-nh_nrm = 'No'.
          wa_nh-nh_abnrm = 'Yes'.
        ENDIF.

        IF wa_endocri-zeolas EQ 'YES'.
          wa_eolas-eolas_nrm = 'Yes'.
          wa_eolas-eolas_abnrm = 'No'.
        ELSEIF wa_endocri-zeolas EQ 'NO'.
          wa_eolas-eolas_nrm = 'No'.
          wa_eolas-eolas_abnrm = 'Yes'.
        ENDIF.

        IF wa_endocri-zeoaparistpohrm EQ 'YES'.
          wa_eaprist-eaprist_nrm = 'Yes'.
          wa_eaprist-eaprist_abnrm = 'No'.
        ELSEIF wa_endocri-zeoaparistpohrm EQ 'NO'.
          wa_eaprist-eaprist_nrm = 'No'.
          wa_eaprist-eaprist_abnrm = 'Yes'.
        ENDIF.

        IF wa_endocri-zossfobtwi EQ 'YES'.
          wa_ossobtwi-ossobtwi_nrm = 'Yes'.
          wa_ossobtwi-ossobtwi_abnrm = 'No'.
        ELSEIF wa_endocri-zossfobtwi EQ 'NO'.
          wa_ossobtwi-ossobtwi_nrm = 'No'.
          wa_ossobtwi-ossobtwi_abnrm = 'Yes'.
        ENDIF.

        IF wa_endocri-zcni EQ 'YES'.
          wa_cni-cni_nrm = 'Yes'.
          wa_cni-cni_abnrm = 'No'.
        ELSEIF wa_endocri-zcni EQ 'NO'.
          wa_cni-cni_nrm = 'No'.
          wa_cni-cni_abnrm = 'Yes'.
        ENDIF.

        IF wa_endocri-znosd EQ 'YES'.
          wa_nsd-nsd_nrm = 'Yes'.
          wa_nsd-nsd_abnrm = 'No'.
        ELSEIF wa_endocri-znosd EQ 'NO'.
          wa_nsd-nsd_nrm = 'No'.
          wa_nsd-nsd_abnrm = 'Yes'.
        ENDIF.

        IF wa_endocri-zdtris EQ 'YES'.
          wa_dtris-dtris_nrm = 'Yes'.
          wa_dtris-dtris_abnrm = 'No'.
        ELSEIF wa_endocri-zdtris EQ 'NO'.
          wa_dtris-dtris_nrm = 'No'.
          wa_dtris-dtris_abnrm = 'Yes'.
        ENDIF.

        IF wa_endocri-zruol EQ 'YES'.
          wa_rul-rul_nrm = 'Yes'.
          wa_rul-rul_abnrm = 'No'.
        ELSEIF wa_endocri-zruol EQ 'NO'.
          wa_rul-rul_nrm = 'No'.
          wa_rul-rul_abnrm = 'Yes'.
        ENDIF.

        IF wa_endocri-zntat EQ 'YES'.
          wa_ntt-ntt_nrm = 'Yes'.
          wa_ntt-ntt_abnrm = 'No'.
        ELSEIF wa_endocri-zntat EQ 'NO'.
          wa_ntt-ntt_nrm = 'No'.
          wa_ntt-ntt_abnrm = 'Yes'.
        ENDIF.

        SORT : it_endocrinology_med BY slno ASCENDING.
        DATA(note_flag) = 1.
        LOOP AT it_endocrinology_med ASSIGNING FIELD-SYMBOL(<fs_med_pdf>).
          wa_medicine-medicine_name  =  <fs_med_pdf>-medcinname.
          wa_medicine-route  =       <fs_med_pdf>-route .
          wa_medicine-dosage =       <fs_med_pdf>-dosage.
          wa_medicine-value  =       <fs_med_pdf>-value .
          wa_medicine-duration  =    <fs_med_pdf>-duration .
          wa_medicine-when   =       <fs_med_pdf>-zwhen .
          IF <fs_med_pdf>-note IS NOT INITIAL.
            IF note_flag = 1.
              wa_note-notetxt = 'NOTE :'.
              note_flag += 1.
            ENDIF.
            CONCATENATE <fs_med_pdf>-medcinname ':' <fs_med_pdf>-note INTO wa_note-notevalue SEPARATED BY space.
            APPEND wa_note TO it_note.
            CLEAR:  wa_note.
          ENDIF.

          APPEND wa_medicine TO it_medicine.
          CLEAR: wa_medicine.
        ENDLOOP.

        APPEND wa_tm TO it_tm.
        CLEAR: wa_tm.
        APPEND wa_nthn TO it_nthn.
        CLEAR: wa_nthn.
        APPEND wa_nean TO it_nean.
        CLEAR: wa_nean.
        APPEND wa_oeeactm TO it_oeeactm.
        CLEAR: wa_oeeactm.
        APPEND wa_aoh TO it_aoh.
        CLEAR: wa_aoh.
        APPEND wa_inmst TO it_inmst.
        CLEAR: wa_inmst.
        APPEND wa_iltg TO it_iltg.
        CLEAR: wa_iltg.
        APPEND wa_eoo TO it_eoo.
        CLEAR: wa_eoo.
        APPEND wa_iob TO it_iob.
        CLEAR: wa_iob.
        APPEND wa_pobaa TO it_pobaa.
        CLEAR: wa_pobaa.
        APPEND wa_iocl TO it_iocl.
        CLEAR: wa_iocl.
        APPEND wa_eopai TO it_eopai.
        CLEAR: wa_eopai.
        APPEND wa_oeodps TO it_oeodps.
        CLEAR: wa_oeodps.
        APPEND wa_nre TO it_nre.
        CLEAR: wa_nre.
        APPEND wa_coa TO it_coa.
        CLEAR: wa_coa.
        APPEND wa_cop TO it_cop.
        CLEAR: wa_cop.
        APPEND wa_poc TO it_poc.
        CLEAR: wa_poc.
        APPEND wa_ngas TO it_ngas.
        CLEAR: wa_ngas.
        APPEND wa_dcoc TO it_dcoc.
        CLEAR: wa_dcoc.
        APPEND wa_rom TO it_rom.
        CLEAR: wa_rom.
        APPEND wa_ahwnasm TO it_ahwnasm.
        CLEAR: wa_ahwnasm.
        APPEND wa_ca TO it_ca.
        CLEAR: wa_ca.
        APPEND wa_aba TO it_aba.
        CLEAR: wa_aba.
        APPEND wa_fa TO it_fa.
        CLEAR: wa_fa.
        APPEND wa_pp TO it_pp.
        CLEAR: wa_pp.
        APPEND wa_efeav TO it_efeav.
        CLEAR: wa_efeav.
        APPEND wa_apa TO it_apa.
        CLEAR: wa_apa.
        APPEND wa_aao TO it_aao.
        CLEAR: wa_aao.
        APPEND wa_iji TO it_iji.
        CLEAR: wa_iji.
        APPEND wa_mi TO it_mi.
        CLEAR: it_mi.
        APPEND wa_abswnm TO it_abswnm.
        CLEAR: wa_abswnm.
        APPEND wa_nh TO it_nh.
        CLEAR: wa_nh.
        APPEND wa_eolas TO it_eolas.
        CLEAR: wa_eolas.
        APPEND wa_eaprist TO it_eaprist.
        CLEAR: wa_eaprist.
        APPEND wa_ossobtwi TO it_ossobtwi.
        CLEAR: wa_ossobtwi.
        APPEND wa_cni TO it_cni.
        CLEAR: wa_cni.
        APPEND wa_nsd TO it_nsd.
        CLEAR: wa_nsd.
        APPEND wa_dtris TO it_dtris.
        CLEAR: wa_dtris.
        APPEND wa_rul TO it_rul.
        CLEAR: wa_rul.
        APPEND wa_ntt TO it_ntt.
        CLEAR: wa_ntt.
        APPEND wa_neck_abnrmfnd TO it_neck_abnrmfnd.
        CLEAR: wa_neck_abnrmfnd.
        APPEND wa_ears_abnrmfnd TO it_ears_abnrmfnd.
        CLEAR: wa_ears_abnrmfnd.
        APPEND wa_chest_abnrmfnd TO it_chest_abnrmfnd.
        CLEAR: wa_chest_abnrmfnd.
        APPEND wa_eyes_abnrmfnd TO it_eyes_abnrmfnd.
        CLEAR: wa_eyes_abnrmfnd.
        APPEND wa_resp_abnrmfnd TO it_resp_abnrmfnd.
        CLEAR: wa_resp_abnrmfnd.
        APPEND wa_muscu_abnrmfnd TO it_muscu_abnrmfnd.
        CLEAR: wa_muscu_abnrmfnd.
        APPEND wa_card_abnrmfnd TO it_card_abnrmfnd.
        CLEAR: wa_card_abnrmfnd.
        APPEND wa_psy_abnrmfnd TO it_psy_abnrmfnd.
        CLEAR: wa_psy_abnrmfnd.
        APPEND wa_gas_abnrmfnd TO it_gas_abnrmfnd.
        CLEAR: wa_gas_abnrmfnd.
        APPEND wa_neu_abnrmfnd TO it_neu_abnrmfnd.
        CLEAR: wa_neu_abnrmfnd.
        APPEND wa_skin_abnrmfnd TO it_skin_abnrmfnd.
        CLEAR: wa_skin_abnrmfnd.

        MOVE-CORRESPONDING it_tm TO wa_final-tm.
        MOVE-CORRESPONDING it_nthn TO wa_final-nthn.
        MOVE-CORRESPONDING it_nean TO wa_final-nean.
        MOVE-CORRESPONDING it_oeeactm TO wa_final-oeeactm.
        MOVE-CORRESPONDING it_aoh TO wa_final-aoh.
        MOVE-CORRESPONDING it_inmst TO wa_final-inmst.
        MOVE-CORRESPONDING it_iltg TO wa_final-iltg.
        MOVE-CORRESPONDING it_eoo TO wa_final-eoo.
        MOVE-CORRESPONDING it_iob TO wa_final-iob.
        MOVE-CORRESPONDING it_pobaa TO wa_final-pobaa.
        MOVE-CORRESPONDING it_iocl TO wa_final-iocl.
        MOVE-CORRESPONDING it_eopai TO wa_final-eopai.
        MOVE-CORRESPONDING it_oeodps TO wa_final-oeodps.
        MOVE-CORRESPONDING it_nre TO wa_final-nre.
        MOVE-CORRESPONDING it_coa TO wa_final-coa.
        MOVE-CORRESPONDING it_cop TO wa_final-cop.
        MOVE-CORRESPONDING it_poc TO wa_final-poc.
        MOVE-CORRESPONDING it_ngas TO wa_final-ngas.
        MOVE-CORRESPONDING it_dcoc TO wa_final-dcoc.
        MOVE-CORRESPONDING it_rom TO wa_final-rom.
        MOVE-CORRESPONDING it_poh TO wa_final-poh.
        MOVE-CORRESPONDING it_ahwnasm TO wa_final-ahwnasm.
        MOVE-CORRESPONDING it_ca TO wa_final-ca.
        MOVE-CORRESPONDING it_aba TO wa_final-aba.
        MOVE-CORRESPONDING it_fa TO wa_final-fa.
        MOVE-CORRESPONDING it_pp TO wa_final-pp.
        MOVE-CORRESPONDING it_efeav  TO wa_final-efeav.
        MOVE-CORRESPONDING it_apa TO wa_final-apa.
        MOVE-CORRESPONDING it_aao TO wa_final-aao.
        MOVE-CORRESPONDING it_iji TO wa_final-iji.
        MOVE-CORRESPONDING it_mi TO wa_final-mi.
        MOVE-CORRESPONDING it_abswnm TO wa_final-abswnm.
        MOVE-CORRESPONDING it_nh TO wa_final-nh.
        MOVE-CORRESPONDING it_eolas TO wa_final-eolas.
        MOVE-CORRESPONDING it_eaprist TO wa_final-eaprist.
        MOVE-CORRESPONDING it_ossobtwi TO wa_final-ossobtwi.
        MOVE-CORRESPONDING it_cni TO wa_final-cni.
        MOVE-CORRESPONDING it_nsd TO wa_final-nsd.
        MOVE-CORRESPONDING it_dtris TO wa_final-dtris.
        MOVE-CORRESPONDING it_rul TO wa_final-rul.
        MOVE-CORRESPONDING it_ntt TO wa_final-ntt.
        MOVE-CORRESPONDING it_neck_abnrmfnd TO wa_final-neck_abnrmfnd.
        MOVE-CORRESPONDING it_ears_abnrmfnd TO wa_final-ears_abnrmfnd.
        MOVE-CORRESPONDING it_chest_abnrmfnd TO wa_final-chest_abnrmfnd.
        MOVE-CORRESPONDING it_resp_abnrmfnd TO wa_final-resp_abnrmfnd.
        MOVE-CORRESPONDING it_muscu_abnrmfnd TO wa_final-muscu_abnrmfnd.
        MOVE-CORRESPONDING it_psy_abnrmfnd TO wa_final-psy_abnrmfnd.
        MOVE-CORRESPONDING it_gas_abnrmfnd TO wa_final-gas_abnrmfnd.
        MOVE-CORRESPONDING it_neu_abnrmfnd TO wa_final-neu_abnrmfnd.
        MOVE-CORRESPONDING it_skin_abnrmfnd TO wa_final-skin_abnrmfnd.
        MOVE-CORRESPONDING it_eyes_abnrmfnd TO wa_final-eyes_abnrmfnd.
        MOVE-CORRESPONDING it_card_abnrmfnd TO wa_final-card_abnrmfnd.
        MOVE-CORRESPONDING it_medicine TO wa_final-medicine.
        MOVE-CORRESPONDING it_note TO wa_final-note.


        DATA(lo_xml_conv) = cl_sxml_string_writer=>create( type = if_sxml=>co_xt_xml10 ).
        CALL TRANSFORMATION zopd_endocrinology_trans SOURCE root = wa_final  RESULT XML lo_xml_conv.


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

        " Prepare form name based on location
        DATA(lv_form_name) = COND string( WHEN wa_patient-zloc_detl = 'KOLKATA'
                                           THEN 'endocrinology'
                                          WHEN wa_patient-zloc_detl = 'SILIGURI'
                                           THEN 'ZSL_ENDOCRINOLOGY' ).

        " Dynamically construct the endpoint string (Note the shorter URL path here)
        DATA(lv_endpoint1) = |https://adsrestapi-formsprocessing.cfapps.us10.hana.ondemand.com/v1/forms/{ lv_form_name }|.

* End Changes by Ishani Jana

        TRY.
            "create http destination by url; API endpoint for API sandbox
            DATA(lo_http_destination2_rcpt) =
            cl_http_destination_provider=>create_by_url( lv_endpoint1 ).           " Added by Ishani Jana
*             cl_http_destination_provider=>create_by_url( 'https://adsrestapi-formsprocessing.cfapps.us10.hana.ondemand.com/v1/forms/endocrinology' ).

            CLEAR lv_endpoint1.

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
                  cr_abap_data  = rs_form
              ).

            ENDIF.
          CATCH cx_http_dest_provider_error cx_web_http_client_error cx_web_message_error.
            "error handling
        ENDTRY.


        TRY.

            DATA(lv_endpoint2) = |https://adsrestapi-formsprocessing.cfapps.us10.hana.ondemand.com/v1/forms/{ lv_form_name }/templates/{ lv_form_name }|.   " Added by Ishani Jana

            "create http destination by url; API endpoint for API cl_http_destination_provider=>create_by_url( lv_endpoint2 ).sandbox
            DATA(lo_http_destination3_rcpt) =
            cl_http_destination_provider=>create_by_url( lv_endpoint2 ).                        " Added by Ishani Jana
*              cl_http_destination_provider=>create_by_url( 'https://adsrestapi-formsprocessing.cfapps.us10.hana.ondemand.com/v1/forms/endocrinology/templates/endocrinology' ).

            CLEAR lv_endpoint2.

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
              cr_abap_data  = rs_template
          ).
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
                trace_level = 2 "Use 0 in production environment
                )
              IMPORTING
                ev_trace_string = DATA(lv_trace)
                ev_pdf          = DATA(lv_pdf)
            ).

          CATCH cx_fp_ads_util.
            "handle exception
        ENDTRY.

        wa_endocri-end_attachment = lv_pdf.
        wa_endocri-endmimetype = 'APPLICATION/PDF'.

        CONCATENATE wa_endocri-opdbill '.PDF' INTO wa_endocri-endfilename.

        MODIFY lt_endocri_pdf FROM wa_endocri TRANSPORTING end_attachment endmimetype endfilename WHERE zuuid EQ wa_endocri-zuuid.

        MODIFY ENTITIES OF zopd_i_endocrinology IN LOCAL MODE
        ENTITY zopd_i_endocrinology
        UPDATE FIELDS ( end_attachment endmimetype endfilename )
        WITH CORRESPONDING #( lt_endocri_pdf )
        REPORTED DATA(report_pdf)
        FAILED DATA(failed_pdf).

        READ ENTITIES OF zopd_i_endocrinology IN LOCAL MODE
        ENTITY zopd_i_endocrinology
        ALL FIELDS WITH
        CORRESPONDING #( keys )
        RESULT DATA(final).

        result = VALUE #( FOR finals IN final
                 ( %tky   = finals-%tky
                   %param = finals ) ).
      ELSE.
        DATA reported_patient LIKE LINE OF reported-zopd_i_endocrinology.

        reported_patient-%msg = new_message_with_text(
          severity = if_abap_behv_message=>severity-error
          text     = |Please Save The Data First| ).
*        REPORTED_PHAR_BILL_LI-%MSG = conv c( 'test |{ component_permission_request-name }|').

        APPEND reported_patient  TO reported-zopd_i_endocrinology.

      ENDIF.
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

    READ ENTITIES OF zopd_i_endocrinology IN LOCAL MODE
       ENTITY zopd_i_endocrinology ALL FIELDS WITH
       CORRESPONDING #( keys ) RESULT DATA(it_endo).
    LOOP AT it_endo INTO DATA(wa_endo).


      SELECT SINGLE * FROM zopd_nurse_presc WHERE opdbill = @wa_endo-opdbill INTO @DATA(ls_nur_detl).
      IF ls_nur_detl-painscore IS NOT INITIAL.
        DATA(pain_screen) = 'YES'.
      ENDIF.

      MODIFY ENTITIES OF zopd_i_endocrinology IN LOCAL MODE
      ENTITY zopd_i_endocrinology
      UPDATE FIELDS ( zphysbp zphysubp zphyprr zphyres zphytemp zphyht zphywt zphynote )
      WITH VALUE #( ( %key = wa_endo-%key
                      %is_draft = wa_endo-%is_draft

                      zphysubp          =  ls_nur_detl-bodypres
                      zphytemp          =  ls_nur_detl-bodytemp
                      zphyres           =  ls_nur_detl-resprate
                      zphyht            =  ls_nur_detl-height
                      zphywt            =  ls_nur_detl-weight
                      zphyprr           = ls_nur_detl-pulse
                      zphybmi           =  ls_nur_detl-bmi
                      zphynote          =  ls_nur_detl-emrnote
                      zpainscore        =  ls_nur_detl-painscore
                      zpainscrn         =  pain_screen
                  %control  = VALUE #(

                      zphysubp           = if_abap_behv=>mk-on
                      zphytemp           = if_abap_behv=>mk-on
                      zphyres            = if_abap_behv=>mk-on
                      zphyht             = if_abap_behv=>mk-on
                      zphywt             = if_abap_behv=>mk-on
                      zphyprr            = if_abap_behv=>mk-on
                      zphybmi            = if_abap_behv=>mk-on
                      zphynote           = if_abap_behv=>mk-on
                      zpainscore         = if_abap_behv=>mk-on
                      zpainscrn          = if_abap_behv=>mk-on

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
    WHERE appname = 'ENDOCRI'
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

    IF requested_authorizations-%action-endocri = if_abap_behv=>mk-on.
      IF ls_auth-readflag = abap_true.
        result-%action-endocri =  if_abap_behv=>auth-allowed.
      ELSE.
        result-%action-endocri =  if_abap_behv=>auth-unauthorized .
      ENDIF.
    ENDIF."

  ENDMETHOD.

  METHOD earlynumbering_cba_med.

    SELECT opdbill, slno, zuuid FROM zendocrino_meddt
       FOR ALL ENTRIES IN @entities
       WHERE opdbill = @entities-opdbill
       AND zuuid = @entities-zuuid
        INTO TABLE @DATA(lt_tab).
    DATA lv_itemno TYPE zopd_doc_ser-slno.
    DATA lv_s TYPE zopd_doc_ser-slno.
    DATA(lt_final_keys) = entities.
    LOOP AT lt_final_keys INTO DATA(ls_final_key) .

      SELECT MAX( slno ) FROM zendocrino_med
       WHERE opd_bill = @ls_final_key-opdbill
       AND zuuid = @ls_final_key-zuuid
       INTO @DATA(lv_itemno_db).

      SELECT MAX( slno ) FROM @lt_tab AS itemkeys
       WHERE opdbill = @ls_final_key-opdbill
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
          lv_s = lv_s + 1.
          ls_item-slno = lv_s.
        ENDIF.

*       ls_item-slno = lv_itemno.
        ls_item-opdbill = ls_final_key-opdbill.
        ls_item-zuuid = ls_final_key-zuuid.
        APPEND VALUE #( %cid = ls_item-%cid  %is_draft = ls_item-%is_draft %key = ls_item-%key  ) TO mapped-zopd_i_endocrn_med.

      ENDLOOP.
      CLEAR : lv_itemno_db.
    ENDLOOP.


  ENDMETHOD.

*****************************Ajit Kumar Giri 08.11.2025*******************************************************************************
  METHOD setdata.

    READ ENTITIES OF zopd_i_endocrinology IN LOCAL MODE ENTITY zopd_i_endocrinology ALL FIELDS WITH
                                              CORRESPONDING #( keys ) RESULT DATA(it_endocrinology).
    LOOP AT it_endocrinology INTO DATA(ls_endocrinology).
      IF it_endocrinology[ 1 ]-prev_data = 'Yes'.
        SELECT patient_id FROM zopd_bill
            FOR ALL ENTRIES IN @keys
              WHERE opd_bill = @keys-opdbill
              INTO  @DATA(it_pat).
        ENDSELECT.

        SELECT * FROM zopd_endocrino
           WHERE patientid  = @it_pat
           INTO TABLE @DATA(it_anten_med).

        SORT it_anten_med BY zcreatedat DESCENDING.

        READ TABLE it_anten_med INDEX 1 INTO DATA(ls_anten_med).

        READ ENTITIES OF zopd_i_endocrinology IN LOCAL MODE
               ENTITY zopd_i_endocrinology BY \_med ALL FIELDS WITH
               CORRESPONDING #( keys )
               RESULT DATA(it_endocrinology_med).

        SELECT * FROM zendocrino_med
                WHERE opd_bill = @ls_anten_med-opd_bill
                INTO TABLE @DATA(it_item).

        SORT it_item BY slno ASCENDING.

        MODIFY ENTITIES OF zopd_i_endocrinology IN LOCAL MODE
                  ENTITY zopd_i_endocrinology
                  UPDATE FIELDS ( patientname patientid gender zage zageunit payername doctorname zdate zchiefcomp zhistprstill
                                  zallregypro zpainscrn zpainscore zpainmngt zpainloc zpaindura zpainchar zpainfreq zpastmedhist
                                  zfamilyhist zsocialhist zcurrmedi zphyprr
                                  zgapdeve zgapnutri zgapothers ztenmas znthon zneckabnrm znean zoeeactm zaoh zionmsat
                                  zioltag zeoo zearabnrm ziob zpobaa zchestabnrm ziocal zeopai zoeoodaps zeyeabnrm znre zcta zctp
                                  zpoc zrespabnrm zngas zdcoc zrom zmuscabnrm zpoh zaohwnoasam zca zaba zfa zpp zeoeav zcardioabnrm
                                  zappa zaoo zijai zmi zpsyabnrm zaswnm znoh zeolas zeoaparistpohrm zossfobtwi zgasabnrm zcni znosd
                                  zdtris zneuroabnrm zruol zntat zskinabnrm zprodia ztreatinvpln ztreatmlt ztreathosp ztreatextmlen
                                  remarks ifother followdate end_attachment endmimetype endfilename )

       WITH VALUE #( ( %key      = ls_endocrinology-%key
                                  %is_draft = ls_endocrinology-%is_draft
             patientname             = ls_anten_med-patientname
             patientid               = ls_anten_med-patientid
             gender                  = ls_anten_med-gender
             zage                    = ls_anten_med-zage
             zageunit                = ls_anten_med-zage_unit
             payername               = ls_anten_med-payername
             doctorname              = ls_anten_med-doctorname
             zdate                   = ls_anten_med-zdate
             zchiefcomp              = ls_anten_med-zchief_comp
             zhistprstill            = ls_anten_med-zhist_prst_ill
             zallregypro             = ls_anten_med-zallregy_pro
             zpainscrn               = ls_anten_med-zpain_scrn
             zpainscore              = ls_anten_med-zpain_score
             zpainmngt               = ls_anten_med-zpain_mngt
             zpainloc                = ls_anten_med-zpain_loc
             zpaindura               = ls_anten_med-zpain_dura
             zpainchar               = ls_anten_med-zpain_char
             zpainfreq               = ls_anten_med-zpain_freq
             zpastmedhist            = ls_anten_med-zpast_med_hist
             zfamilyhist             = ls_anten_med-zfamily_hist
             zsocialhist             = ls_anten_med-zsocial_hist
             zcurrmedi               = ls_anten_med-zcurr_medi
             zphyprr                 = ls_anten_med-zphy_prr
             zgapdeve                = ls_anten_med-zgap_deve
             zgapnutri               = ls_anten_med-zgap_nutri
             zgapothers              = ls_anten_med-zgap_others
             ztenmas                 = ls_anten_med-ztenmas
             znthon                  = ls_anten_med-znthon
             zneckabnrm              = ls_anten_med-zneck_abnrm
             znean                   = ls_anten_med-znean
             zoeeactm                = ls_anten_med-zoeeactm
             zaoh                    = ls_anten_med-zaoh
             zionmsat                = ls_anten_med-zionmsat
             zioltag                 = ls_anten_med-zioltag
             zeoo                    = ls_anten_med-zeoo
             zearabnrm               = ls_anten_med-zear_abnrm
             ziob                    = ls_anten_med-ziob
             zpobaa                  = ls_anten_med-zpobaa
             zchestabnrm             = ls_anten_med-zchest_abnrm
             ziocal                  = ls_anten_med-ziocal
             zeopai                  = ls_anten_med-zeopai
             zoeoodaps               = ls_anten_med-zoeoodaps
             zeyeabnrm               = ls_anten_med-zeye_abnrm
             znre                    = ls_anten_med-znre
             zcta                    = ls_anten_med-zcta
             zctp                    = ls_anten_med-zctp
             zpoc                    = ls_anten_med-zpoc
             zrespabnrm              = ls_anten_med-zresp_abnrm
             zngas                   = ls_anten_med-zngas
             zdcoc                   = ls_anten_med-zdcoc
             zrom                    = ls_anten_med-zrom
             zmuscabnrm              = ls_anten_med-zmusc_abnrm
             zpoh                    = ls_anten_med-zpoh
             zaohwnoasam             = ls_anten_med-zaohwnoasam
             zca                     = ls_anten_med-zca
             zaba                    = ls_anten_med-zaba
             zfa                     = ls_anten_med-zfa
             zpp                     = ls_anten_med-zpp
             zeoeav                  = ls_anten_med-zeoeav
             zcardioabnrm            = ls_anten_med-zcardio_abnrm
             zappa                   = ls_anten_med-zappa
             zaoo                    = ls_anten_med-zaoo
             zijai                   = ls_anten_med-zijai
             zmi                     = ls_anten_med-zmi
             zpsyabnrm               = ls_anten_med-zpsy_abnrm
             zaswnm                  = ls_anten_med-zaswnm
             znoh                    = ls_anten_med-znoh
             zeolas                  = ls_anten_med-zeolas
             zeoaparistpohrm         = ls_anten_med-zeoaparistpohrm
             zossfobtwi              = ls_anten_med-zossfobtwi
             zgasabnrm               = ls_anten_med-zgas_abnrm
             zcni                    = ls_anten_med-zcni
             znosd                   = ls_anten_med-znosd
            zdtris                   = ls_anten_med-zdtris
            zneuroabnrm              = ls_anten_med-zneuro_abnrm
            zruol                    = ls_anten_med-zruol
            zntat                    = ls_anten_med-zntat
            zskinabnrm               = ls_anten_med-zskin_abnrm
            zprodia                  = ls_anten_med-zpro_dia
            ztreatinvpln             = ls_anten_med-ztreat_inv_pln
            ztreatmlt                = ls_anten_med-ztreat_mlt
            ztreathosp               = ls_anten_med-ztreat_hosp
            ztreatextmlen            = ls_anten_med-ztreat_extm_len
             remarks                 = ls_anten_med-remarks
             ifother                 = ls_anten_med-ifother
             followdate              = ls_anten_med-followdate
             end_attachment          = ls_anten_med-end__attachment
             endmimetype             = ls_anten_med-end_mimetype
             endfilename             = ls_anten_med-end_filename

            %control  = VALUE #(
             patientname             = if_abap_behv=>mk-on
             patientid               = if_abap_behv=>mk-on
             gender                  = if_abap_behv=>mk-on
             zage                    = if_abap_behv=>mk-on
             zageunit                = if_abap_behv=>mk-on
             payername               = if_abap_behv=>mk-on
             doctorname              = if_abap_behv=>mk-on
             zdate                   = if_abap_behv=>mk-on
             zchiefcomp              = if_abap_behv=>mk-on
             zhistprstill            = if_abap_behv=>mk-on
             zallregypro             = if_abap_behv=>mk-on
             zpainscrn               = if_abap_behv=>mk-on
             zpainscore              = if_abap_behv=>mk-on
             zpainmngt               = if_abap_behv=>mk-on
             zpainloc                = if_abap_behv=>mk-on
             zpaindura               = if_abap_behv=>mk-on
             zpainchar               = if_abap_behv=>mk-on
             zpainfreq               = if_abap_behv=>mk-on
             zpastmedhist            = if_abap_behv=>mk-on
             zfamilyhist             = if_abap_behv=>mk-on
             zsocialhist             = if_abap_behv=>mk-on
             zcurrmedi               = if_abap_behv=>mk-on
             zphyprr                 = if_abap_behv=>mk-on
             zgapdeve                = if_abap_behv=>mk-on
             zgapnutri               = if_abap_behv=>mk-on
             zgapothers              = if_abap_behv=>mk-on
             ztenmas                 = if_abap_behv=>mk-on
             znthon                  = if_abap_behv=>mk-on
             zneckabnrm              = if_abap_behv=>mk-on
             znean                   = if_abap_behv=>mk-on
             zoeeactm                = if_abap_behv=>mk-on
             zaoh                    = if_abap_behv=>mk-on
             zionmsat                = if_abap_behv=>mk-on
             zioltag                 = if_abap_behv=>mk-on
             zeoo                    = if_abap_behv=>mk-on
             zearabnrm               = if_abap_behv=>mk-on
             ziob                    = if_abap_behv=>mk-on
             zpobaa                  = if_abap_behv=>mk-on
             zchestabnrm             = if_abap_behv=>mk-on
             ziocal                  = if_abap_behv=>mk-on
             zeopai                  = if_abap_behv=>mk-on
             zoeoodaps               = if_abap_behv=>mk-on
             zeyeabnrm               = if_abap_behv=>mk-on
             znre                    = if_abap_behv=>mk-on
             zcta                    = if_abap_behv=>mk-on
             zctp                    = if_abap_behv=>mk-on
             zpoc                    = if_abap_behv=>mk-on
             zrespabnrm              = if_abap_behv=>mk-on
             zngas                   = if_abap_behv=>mk-on
             zdcoc                   = if_abap_behv=>mk-on
             zrom                    = if_abap_behv=>mk-on
             zmuscabnrm              = if_abap_behv=>mk-on
             zpoh                    = if_abap_behv=>mk-on
             zaohwnoasam             = if_abap_behv=>mk-on
             zca                     = if_abap_behv=>mk-on
             zaba                    = if_abap_behv=>mk-on
             zfa                     = if_abap_behv=>mk-on
             zpp                     = if_abap_behv=>mk-on
             zeoeav                  = if_abap_behv=>mk-on
             zcardioabnrm            = if_abap_behv=>mk-on
             zappa                   = if_abap_behv=>mk-on
             zaoo                    = if_abap_behv=>mk-on
             zijai                   = if_abap_behv=>mk-on
             zmi                     = if_abap_behv=>mk-on
             zpsyabnrm               = if_abap_behv=>mk-on
             zaswnm                  = if_abap_behv=>mk-on
             znoh                    = if_abap_behv=>mk-on
             zeolas                  = if_abap_behv=>mk-on
             zeoaparistpohrm         = if_abap_behv=>mk-on
             zossfobtwi              = if_abap_behv=>mk-on
             zgasabnrm               = if_abap_behv=>mk-on
             zcni                    = if_abap_behv=>mk-on
             znosd                   = if_abap_behv=>mk-on
            zdtris                   = if_abap_behv=>mk-on
            zneuroabnrm              = if_abap_behv=>mk-on
            zruol                    = ls_anten_med-zruol
            zntat                    = if_abap_behv=>mk-on
            zskinabnrm               = if_abap_behv=>mk-on
            zprodia                  = if_abap_behv=>mk-on
            ztreatinvpln             = if_abap_behv=>mk-on
            ztreatmlt                = if_abap_behv=>mk-on
            ztreathosp               = if_abap_behv=>mk-on
            ztreatextmlen            = if_abap_behv=>mk-on
             remarks                 = if_abap_behv=>mk-on
             ifother                 = if_abap_behv=>mk-on
             followdate              = if_abap_behv=>mk-on
             end_attachment          = if_abap_behv=>mk-on
             endmimetype             = if_abap_behv=>mk-on
             endfilename             = if_abap_behv=>mk-on

            ) ) ).

        LOOP AT it_item INTO DATA(ls_item).
          READ TABLE it_endocrinology_med INTO DATA(ls_child) WITH KEY opdbill = ls_item-opd_bill.
          ls_child-%is_draft  = '01'.
          ls_child-prev_data  = 'Yes'.
          ls_child-zuuid      = ls_endocrinology-zuuid.
          ls_child-opdbill    = ls_endocrinology-opdbill.
          ls_child-slno       = ls_item-slno.
          ls_child-medcinname = ls_item-medcinname.
          ls_child-route      = ls_item-route.
          ls_child-dosage     = ls_item-dosage.
          ls_child-value      = ls_item-value.
          ls_child-duration   = ls_item-duration.
          ls_child-zwhen      = ls_item-zwhen.
          ls_child-note       = ls_item-note.
          APPEND ls_child TO it_endocrinology_med.

          CLEAR: ls_child,ls_item.
        ENDLOOP.

        MODIFY ENTITIES OF zopd_i_endocrinology IN LOCAL MODE
          ENTITY zopd_i_endocrinology
            CREATE BY \_med
              AUTO FILL CID
              FIELDS ( medcinname route dosage value duration zwhen note )
              WITH VALUE #(
                FOR ls_c IN it_endocrinology_med
                  ( %is_draft = if_abap_behv=>mk-on
                    %key      = ls_endocrinology-%key          " parent key
                    %target   = VALUE #(
                      ( %is_draft = if_abap_behv=>mk-on
                        prev_data  = ls_c-prev_data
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

  METHOD mandatory_field_check.
    DATA permission_request TYPE STRUCTURE FOR PERMISSIONS REQUEST zopd_i_endocrinology.
    DATA reported_patient LIKE LINE OF reported-zopd_i_endocrinology.
    DATA(description_permission_request) = CAST cl_abap_structdescr( cl_abap_typedescr=>describe_by_data_ref( REF #( permission_request-%field ) ) ).
    DATA(components_permission_request) = description_permission_request->get_components(  ).

    LOOP AT components_permission_request INTO DATA(component_permission_request).
      permission_request-%field-(component_permission_request-name) = if_abap_behv=>mk-on.
    ENDLOOP.

    " Get current field values
    READ ENTITIES OF zopd_i_endocrinology IN LOCAL MODE
    ENTITY zopd_i_endocrinology
      ALL FIELDS
      WITH CORRESPONDING #( keys )
      RESULT DATA(entities).

    LOOP AT entities INTO DATA(entity).

      GET PERMISSIONS ONLY INSTANCE FEATURES ENTITY zopd_i_endocrinology
                FROM VALUE #( ( %key = entity-%key  ) )
                REQUEST permission_request
                RESULT DATA(permission_result)
                FAILED DATA(failed_permission_result)
                REPORTED DATA(reported_permission_result).

      LOOP AT components_permission_request INTO component_permission_request.

        "permission result for instances (field ( features : instance ) MandFieldInstfeat;) is stored in an internal table.
        "So we have to retrieve the information for the current entity
        "whereas the global information (field ( mandatory ) MandFieldBdef;) is stored in a structure

        IF ( permission_result-instances[ KEY entity opdbill = entity-opdbill zuuid = entity-zuuid    ]-%field-(component_permission_request-name) = if_abap_behv=>fc-f-mandatory OR
             permission_result-global-%field-(component_permission_request-name) = if_abap_behv=>fc-f-mandatory ) AND
             entity-(component_permission_request-name) IS INITIAL.

          APPEND VALUE #( %tky = entity-%tky ) TO failed-zopd_i_endocrinology.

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

          APPEND reported_patient  TO reported-zopd_i_endocrinology.

        ENDIF.
      ENDLOOP.

    ENDLOOP.
  ENDMETHOD.

ENDCLASS.
