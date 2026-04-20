CLASS lhc_zhims_i_ipd_pobill_hd_pack DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.

    METHODS get_instance_features FOR INSTANCE FEATURES
      IMPORTING keys REQUEST requested_features FOR zhims_i_ipd_pobill_hd_package RESULT result.

    METHODS get_instance_authorizations FOR INSTANCE AUTHORIZATION
      IMPORTING keys REQUEST requested_authorizations FOR zhims_i_ipd_pobill_hd_package RESULT result.

    METHODS get_global_authorizations FOR GLOBAL AUTHORIZATION
      IMPORTING REQUEST requested_authorizations FOR zhims_i_ipd_pobill_hd_package RESULT result.

    METHODS fetch_patientdata FOR DETERMINE ON MODIFY
      IMPORTING keys FOR zhims_i_ipd_pobill_hd_package~fetch_patientdata.

ENDCLASS.

CLASS lhc_zhims_i_ipd_pobill_hd_pack IMPLEMENTATION.

  METHOD get_instance_features.
    TRY.
        DATA(lv_user_bp) = cl_abap_context_info=>get_user_business_partner_id( ).
      CATCH cx_abap_context_info_error.
        "handle exception
    ENDTRY.
    SELECT SINGLE * FROM zauth_admin_tab
    WHERE appname = 'IPDPOBILL'
    AND userid = @lv_user_bp
    INTO @DATA(ls_auth).

    READ ENTITIES OF zhims_i_ipd_pobill_hd_package IN LOCAL MODE
        ENTITY zhims_i_ipd_pobill_hd_package ALL FIELDS
        WITH CORRESPONDING #( keys )
        RESULT DATA(lt_pobill).
    LOOP AT lt_pobill INTO DATA(ls_pobill).
      SELECT SINGLE * FROM zyipd_postbil_hd WHERE patient_id  = @ls_pobill-patient_id
            AND adm_id = @ls_pobill-adm_id
            INTO @DATA(pobilldb).

      APPEND VALUE #(

        %tky = ls_pobill-%tky


        %action-edit  = COND #( WHEN ls_auth-updateflag = abap_true
                                   OR pobilldb IS INITIAL
                                   THEN if_abap_behv=>fc-o-enabled
                                   ELSE if_abap_behv=>fc-o-disabled )
        %update = COND #(  WHEN  ls_auth-updateflag = abap_true
                                   OR pobilldb IS INITIAL
                                   THEN if_abap_behv=>fc-o-enabled
                                   ELSE if_abap_behv=>fc-o-disabled )
        %delete = COND #(  WHEN  ls_auth-deleteflag = abap_true
                                   OR pobilldb IS INITIAL
                                   THEN if_abap_behv=>fc-o-enabled
                                   ELSE if_abap_behv=>fc-o-disabled )

                  ) TO result.
    ENDLOOP.
  ENDMETHOD.

  METHOD get_instance_authorizations.
  ENDMETHOD.

  METHOD get_global_authorizations.
  ENDMETHOD.

  METHOD fetch_patientdata.

    READ ENTITY IN LOCAL MODE
     zhims_i_ipd_pobill_hd_package ALL FIELDS WITH
    CORRESPONDING #( keys )
    RESULT DATA(lt_postbill)  .

    DATA(lvpat_id) = lt_postbill[ 1 ]-patient_id.
    DATA(lvadm_id) =  lt_postbill[ 1 ]-adm_id.

    SELECT SINGLE * FROM zipd_fbill_hdr
    WHERE adm_id = @lvadm_id AND patient_id = @lvpat_id
    INTO @DATA(ls_fbilhdr_dtl).
    LOOP AT lt_postbill INTO DATA(ls_item).
      MODIFY ENTITIES OF zhims_i_ipd_pobill_hd_package IN LOCAL MODE
        ENTITY zhims_i_ipd_pobill_hd_package
        UPDATE FIELDS ( either ipd_bill patname zdate  ztime  status tparefno statcount secamt gross_amount
                           befr_gross_amount  package_amount excess_amount service_charge disc_per zdisc_amt
                           znet_amt amount afterd_net_amount annex_gross_amount annex_service_charge annex_znet_amt
                           inadd_items non_sec_amt co_payment_amt approved gstin_no
                           cuky                   )
      WITH VALUE #( (
                         %key                   = ls_item-%key
                         %is_draft              = ls_item-%is_draft
                         either                 =  ls_fbilhdr_dtl-either
                         ipd_bill               =  ls_fbilhdr_dtl-ipd_bill
                         patname                =  ls_fbilhdr_dtl-patname
                         zdate                  =  ls_fbilhdr_dtl-zdate
                         ztime                  =  ls_fbilhdr_dtl-ztime
                         status                 =  ls_fbilhdr_dtl-status
                         tparefno               =  ls_fbilhdr_dtl-tparefno
                         statcount              =  ls_fbilhdr_dtl-statcount
                         secamt                 =  ls_fbilhdr_dtl-secamt
                         gross_amount           =  ls_fbilhdr_dtl-gross_amount
                         befr_gross_amount      =  ls_fbilhdr_dtl-befr_gross_amount
                         package_amount         =  ls_fbilhdr_dtl-package_amount
                         excess_amount          =  ls_fbilhdr_dtl-excess_amount
                         service_charge         =  ls_fbilhdr_dtl-service_charge
                         disc_per               =  ls_fbilhdr_dtl-disc_per
                         zdisc_amt              =  ls_fbilhdr_dtl-zdisc_amt
                         znet_amt               =  ls_fbilhdr_dtl-znet_amt
                         amount                 =  ls_fbilhdr_dtl-amount
                         afterd_net_amount      =  ls_fbilhdr_dtl-afterd_net_amount
                         annex_gross_amount     =  ls_fbilhdr_dtl-annex_gross_amount
                         annex_service_charge   =  ls_fbilhdr_dtl-annex_service_charge
                         annex_znet_amt         =  ls_fbilhdr_dtl-annex_znet_amt
                         inadd_items            =  ls_fbilhdr_dtl-inadd_items
                         non_sec_amt            =  ls_fbilhdr_dtl-non_sec_amt
                         co_payment_amt         =  ls_fbilhdr_dtl-co_payment_amt
                         approved               =  ls_fbilhdr_dtl-approved
                         gstin_no               =  ls_fbilhdr_dtl-gstin_no
                         cuky                   =  ls_fbilhdr_dtl-cuky
                      %control = VALUE #(
                      either                    =  if_abap_behv=>mk-on
                      ipd_bill                  =  if_abap_behv=>mk-on
                      patname                   =  if_abap_behv=>mk-on
                      zdate                     =  if_abap_behv=>mk-on
                      ztime                     =  if_abap_behv=>mk-on
                      status                    =  if_abap_behv=>mk-on
                      tparefno                  =  if_abap_behv=>mk-on
                      statcount                 =  if_abap_behv=>mk-on
                      secamt                    =  if_abap_behv=>mk-on
                      gross_amount              =  if_abap_behv=>mk-on
                      befr_gross_amount         =  if_abap_behv=>mk-on
                      package_amount            =  if_abap_behv=>mk-on
                      excess_amount             =  if_abap_behv=>mk-on
                      service_charge            =  if_abap_behv=>mk-on
                      disc_per                  =  if_abap_behv=>mk-on
                      zdisc_amt                 =  if_abap_behv=>mk-on
                      znet_amt                  =  if_abap_behv=>mk-on
                      amount                    =  if_abap_behv=>mk-on
                      afterd_net_amount         =  if_abap_behv=>mk-on
                      annex_gross_amount        =  if_abap_behv=>mk-on
                      annex_service_charge      =  if_abap_behv=>mk-on
                      annex_znet_amt            =  if_abap_behv=>mk-on
                      inadd_items               =  if_abap_behv=>mk-on
                      non_sec_amt               =  if_abap_behv=>mk-on
                      co_payment_amt            =  if_abap_behv=>mk-on
                      approved                  =  if_abap_behv=>mk-on
                      gstin_no                  =  if_abap_behv=>mk-on
                      cuky                      =  if_abap_behv=>mk-on


                ) ) ) .

    ENDLOOP.
  ENDMETHOD.

ENDCLASS.

CLASS lhc_zhims_i_ipd_pobilladm_pkg_ DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.

    METHODS get_instance_features FOR INSTANCE FEATURES
      IMPORTING keys REQUEST requested_features FOR zhims_i_ipd_pobilladm_pkg_hdr RESULT result.

    METHODS earlynumbering_cba_dt FOR NUMBERING
      IMPORTING entities FOR CREATE zhims_i_ipd_pobilladm_pkg_hdr\_dt.

    METHODS earlynumbering_cba_role FOR NUMBERING
      IMPORTING entities FOR CREATE zhims_i_ipd_pobilladm_pkg_hdr\_role.

    METHODS earlynumbering_cba_srv FOR NUMBERING
      IMPORTING entities FOR CREATE zhims_i_ipd_pobilladm_pkg_hdr\_srv.

    METHODS earlynumbering_cba_subhdr FOR NUMBERING
      IMPORTING entities FOR CREATE zhims_i_ipd_pobilladm_pkg_hdr\_subhdr.

    METHODS sysfields_header FOR DETERMINE ON MODIFY
      IMPORTING keys FOR zhims_i_ipd_pobilladm_pkg_hdr~sysfields_header.

    METHODS mandatory_field FOR VALIDATE ON SAVE
      IMPORTING keys FOR zhims_i_ipd_pobilladm_pkg_hdr~mandatory_field.

ENDCLASS.

CLASS lhc_zhims_i_ipd_pobilladm_pkg_ IMPLEMENTATION.

  METHOD get_instance_features.
    TRY.
        DATA(lv_user_bp) = cl_abap_context_info=>get_user_business_partner_id( ).
      CATCH cx_abap_context_info_error.
        ""handle exception
    ENDTRY.
    SELECT SINGLE * FROM zauth_admin_tab
    WHERE appname = 'IPDADPCK'
    AND userid = @lv_user_bp
    INTO @DATA(ls_auth).

    READ ENTITIES OF zhims_i_ipd_pobill_hd_package IN LOCAL MODE
      ENTITY zhims_i_ipd_pobilladm_pkg_hdr ALL FIELDS WITH
      CORRESPONDING #( keys ) RESULT DATA(lt_pack).

    LOOP AT lt_pack INTO DATA(ls_pack) .

      SELECT SINGLE * FROM zipd_adm_pack_hd WHERE zuuid = @ls_pack-zuuid
      AND adm_id = @ls_pack-adm_id
      AND patient_id = @ls_pack-patient_id
      AND admpack = @ls_pack-admpack
      INTO @DATA(admpackdb).
      APPEND VALUE #(
    %tky = ls_pack-%tky



   %update = COND #(  WHEN (    ls_auth-updateflag = abap_true )
                                   OR admpackdb IS INITIAL
                                   THEN if_abap_behv=>fc-o-enabled
                                   ELSE if_abap_behv=>fc-o-disabled )
   %delete = COND #(  WHEN (   ls_auth-deleteflag = abap_true )
                                   OR admpackdb IS INITIAL
                                   THEN if_abap_behv=>fc-o-enabled
                                   ELSE if_abap_behv=>fc-o-disabled )
    ) TO result.

    ENDLOOP.
  ENDMETHOD.

  METHOD earlynumbering_cba_dt.
    SELECT item_no AS itemno, patient_id AS patientid FROM zadm_pack_dt_pdt
     FOR ALL ENTRIES IN @entities
     WHERE patient_id = @entities-patient_id


      INTO TABLE @DATA(lt_tab).

    DATA(lt_final_keys) = entities.

    LOOP AT lt_final_keys INTO DATA(ls_final_key) .

      SELECT MAX( itemno ) FROM @lt_tab AS itemkeys
       WHERE patientid = @ls_final_key-patient_id
       INTO @DATA(lv_itemno).

      LOOP AT ls_final_key-%target INTO DATA(ls_item).

        lv_itemno += 1.

        ls_item-item_no = lv_itemno.
        ls_item-patient_id = ls_final_key-patient_id.
        APPEND VALUE #( %cid = ls_item-%cid  %is_draft = ls_item-%is_draft  %key = ls_item-%key ) TO mapped-zhims_i_ipd_pobilladm_pkg_dt.

      ENDLOOP.


    ENDLOOP.
  ENDMETHOD.

  METHOD earlynumbering_cba_role.
    SELECT itemno AS itemno, patient_id AS patientid FROM zadm_pck_rol_pdt
       FOR ALL ENTRIES IN @entities
       WHERE patient_id = @entities-patient_id
        INTO TABLE @DATA(lt_tab).

    DATA(lt_final_keys) = entities.

    LOOP AT lt_final_keys INTO DATA(ls_final_key) .

      SELECT MAX( itemno ) FROM @lt_tab AS itemkeys
       WHERE patientid = @ls_final_key-patient_id
       INTO @DATA(lv_itemno).

      LOOP AT ls_final_key-%target INTO DATA(ls_item).

        lv_itemno += 1.

        ls_item-itemno = lv_itemno.
        ls_item-patient_id = ls_final_key-patient_id.
        APPEND VALUE #( %cid = ls_item-%cid  %is_draft = ls_item-%is_draft  %key = ls_item-%key ) TO mapped-zhims_i_ipd_pobilladm_pkg_role.

      ENDLOOP.
    ENDLOOP.
  ENDMETHOD.

  METHOD earlynumbering_cba_srv.
    SELECT item_no AS itemno, patient_id AS patientid FROM zadm_pck_srv_pdt
       FOR ALL ENTRIES IN @entities
       WHERE patient_id = @entities-patient_id


        INTO TABLE @DATA(lt_tab).

    DATA(lt_final_keys) = entities.

    LOOP AT lt_final_keys INTO DATA(ls_final_key) .

      SELECT MAX( itemno ) FROM @lt_tab AS itemkeys
       WHERE patientid = @ls_final_key-patient_id
       INTO @DATA(lv_itemno).

      LOOP AT ls_final_key-%target INTO DATA(ls_item).

        lv_itemno += 1.

        ls_item-item_no = lv_itemno.
        ls_item-patient_id = ls_final_key-patient_id.
        APPEND VALUE #( %cid = ls_item-%cid  %is_draft = ls_item-%is_draft  %key = ls_item-%key ) TO mapped-zhims_i_ipd_pobilladm_pkg_srv.

      ENDLOOP.
    ENDLOOP.
  ENDMETHOD.

  METHOD earlynumbering_cba_subhdr.
    SELECT item_no AS itemno, patient_id AS patientid FROM zadm_pck_sh_pdt
      FOR ALL ENTRIES IN @entities
      WHERE patient_id = @entities-patient_id


       INTO TABLE @DATA(lt_tab).

    DATA(lt_final_keys) = entities.

    LOOP AT lt_final_keys INTO DATA(ls_final_key) .

      SELECT MAX( itemno ) FROM @lt_tab AS itemkeys
       WHERE patientid = @ls_final_key-patient_id
       INTO @DATA(lv_itemno).

      LOOP AT ls_final_key-%target INTO DATA(ls_item).

        lv_itemno += 1.

        ls_item-item_no = lv_itemno.
        ls_item-patient_id = ls_final_key-patient_id.
        APPEND VALUE #( %cid = ls_item-%cid  %is_draft = ls_item-%is_draft  %key = ls_item-%key ) TO mapped-zhims_i_ipd_pobilladm_pkg_sub.

      ENDLOOP.
    ENDLOOP.
  ENDMETHOD.

  METHOD sysfields_header.
    DATA: mapped_resp   TYPE RESPONSE FOR MAPPED zhims_i_ipd_pobill_hd_package,
          failed_resp   TYPE RESPONSE FOR FAILED zhims_i_ipd_pobill_hd_package,
          reported_resp TYPE RESPONSE FOR REPORTED zhims_i_ipd_pobill_hd_package.
    DATA reported_patient LIKE LINE OF reported-zhims_i_ipd_pobilladm_pkg_hdr.
    DATA: validto TYPE zhims_i_ipd_adm_pkg_hdr-validto,
          dbillto TYPE zhims_i_ipd_adm_pkg_hdr-dbillto.
    DATA(valid_from) = cl_abap_context_info=>get_system_date( ).

*
*    DATA(valid_to) = xco_cp=>sy->date( )->add( iv_day = 365
*                                               )->as( xco_cp_time=>format->abap
*                                               )->value.

    READ ENTITIES OF zhims_i_ipd_pobill_hd_package IN LOCAL MODE
    ENTITY zhims_i_ipd_pobilladm_pkg_hdr  ALL FIELDS WITH
     CORRESPONDING #( keys )
    RESULT DATA(ipd_adm_pkg)
     FAILED DATA(ipd_adm_pkg_read_failed).


    LOOP AT ipd_adm_pkg ASSIGNING FIELD-SYMBOL(<pkg>).

      IF  <pkg>-noday_stay IS INITIAL.
        SELECT SINGLE nodays_stay FROM zbhead_hierar_hd WHERE matdes = @<pkg>-admpack
        INTO @DATA(lv_days).
        <pkg>-noday_stay = lv_days.
      ELSE.
        <pkg>-noday_stay = <pkg>-noday_stay.
      ENDIF.
      IF <pkg>-validfrom IS INITIAL.
        <pkg>-validfrom = valid_from.
      ELSE.
        <pkg>-validfrom = <pkg>-validfrom.
      ENDIF.
      <pkg>-validto = <pkg>-validfrom + (  <pkg>-noday_stay - 1 ).
      <pkg>-dbillfrom = <pkg>-validfrom.
      <pkg>-dbillto = <pkg>-validto.
      SELECT SINGLE * FROM zipd_discharge WHERE zadmissionid = @<pkg>-adm_id INTO @DATA(ls_discharge).
      IF ls_discharge IS NOT INITIAL.


        IF ( ls_discharge-zdate  LT <pkg>-dbillfrom OR ls_discharge-zdate LT <pkg>-dbillto )
        OR ( ls_discharge-zdate LT <pkg>-validfrom OR ls_discharge-zdate LT <pkg>-validto  ).

          reported_patient-%msg = new_message_with_text(
                                                       severity = if_abap_behv_message=>severity-error
                                                       text       = | Package Date exceed than Discharged Date| ).

          APPEND reported_patient  TO reported-zhims_i_ipd_pobilladm_pkg_hdr.
          RETURN.
        ENDIF.
      ENDIF.
    ENDLOOP.

    MODIFY ENTITIES OF zhims_i_ipd_pobill_hd_package IN LOCAL MODE
   ENTITY zhims_i_ipd_pobilladm_pkg_hdr

   UPDATE
   FIELDS (  validto dbillfrom dbillto ) WITH
     VALUE #( FOR adm_pkg IN ipd_adm_pkg (

                   %key = adm_pkg-%key
                   %is_draft = adm_pkg-%is_draft

                    validto = <pkg>-validto
                    dbillfrom = <pkg>-dbillfrom
                    dbillto = <pkg>-dbillto

                %control = VALUE #(

                    validto = if_abap_behv=>mk-on
                    dbillfrom = if_abap_behv=>mk-on
                    dbillto = if_abap_behv=>mk-on

                  ) ) )

     MAPPED mapped_resp
     FAILED failed_resp
     REPORTED  reported_resp.

  ENDMETHOD.

  METHOD mandatory_field.
    DATA permission_request TYPE STRUCTURE FOR PERMISSIONS REQUEST zhims_i_ipd_pobilladm_pkg_hdr.
    DATA reported_patient LIKE LINE OF reported-zhims_i_ipd_pobilladm_pkg_hdr.
    DATA(description_permission_request) = CAST cl_abap_structdescr( cl_abap_typedescr=>describe_by_data_ref( REF #( permission_request-%field ) ) ).
    DATA(components_permission_request) = description_permission_request->get_components(  ).

    LOOP AT components_permission_request INTO DATA(component_permission_request).
      permission_request-%field-(component_permission_request-name) = if_abap_behv=>mk-on.
    ENDLOOP.

    READ ENTITIES OF zhims_i_ipd_pobill_hd_package IN LOCAL MODE
    ENTITY zhims_i_ipd_pobilladm_pkg_hdr
    ALL FIELDS
    WITH CORRESPONDING #( keys )
    RESULT DATA(entities).

    LOOP AT entities INTO DATA(entity).

      GET PERMISSIONS ONLY INSTANCE FEATURES ENTITY zhims_i_ipd_pobilladm_pkg_hdr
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

          APPEND VALUE #( %tky = entity-%tky ) TO failed-zhims_i_ipd_pobilladm_pkg_hdr.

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

          APPEND reported_patient  TO reported-zhims_i_ipd_pobilladm_pkg_hdr.

        ENDIF.
      ENDLOOP.
      SELECT SINGLE * FROM zipd_discharge WHERE zadmissionid = @entity-adm_id INTO @DATA(ls_discharge).
      IF ls_discharge IS NOT INITIAL.


        IF ( ls_discharge-zdate  LT entity-dbillfrom OR ls_discharge-zdate LT entity-dbillto )
        OR ( ls_discharge-zdate LT entity-validfrom OR ls_discharge-zdate LT entity-validto  ).
          APPEND VALUE #( %tky = entity-%tky ) TO failed-zhims_i_ipd_pobilladm_pkg_hdr.
          reported_patient-%msg = new_message_with_text(
                                                        severity = if_abap_behv_message=>severity-error
                                                        text       = | Package Date exceed than Discharged Date| ).

          APPEND reported_patient  TO reported-zhims_i_ipd_pobilladm_pkg_hdr.
        ENDIF.
      ENDIF.
    ENDLOOP.
  ENDMETHOD.

ENDCLASS.

CLASS lhc_zhims_i_ipd_pobilladm_pk_3 DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.

    METHODS det_material FOR DETERMINE ON MODIFY
      IMPORTING keys FOR zhims_i_ipd_pobilladm_pkg_srv~det_material.

    METHODS package_date FOR VALIDATE ON SAVE
      IMPORTING keys FOR zhims_i_ipd_pobilladm_pkg_srv~package_date.

ENDCLASS.

CLASS lhc_zhims_i_ipd_pobilladm_pk_3 IMPLEMENTATION.

  METHOD det_material.
    READ ENTITIES OF zhims_i_ipd_pobill_hd_package IN LOCAL MODE
     ENTITY zhims_i_ipd_pobilladm_pkg_hdr BY \_srv
     ALL FIELDS WITH CORRESPONDING #( keys )
     RESULT DATA(lt_service).
    LOOP AT lt_service ASSIGNING FIELD-SYMBOL(<ls_service>).
      SELECT SINGLE * FROM  zvh_ipd_pack_service
        WHERE matdesc = @<ls_service>-service
        INTO @DATA(ls_material).
      <ls_service>-matgrp = ls_material-matgrp.
      <ls_service>-matnr = ls_material-matnr.
      <ls_service>-quanty = ls_material-qty.


    ENDLOOP.
    MODIFY ENTITIES OF zhims_i_ipd_pobill_hd_package IN LOCAL MODE
     ENTITY zhims_i_ipd_pobilladm_pkg_srv
     UPDATE
     FIELDS (  matnr matgrp quanty quan ) WITH
   VALUE #( FOR ls_service IN lt_service (

                 %key = ls_service-%key
                 %is_draft = ls_service-%is_draft

                  matnr = ls_service-matnr
                  matgrp = ls_service-matgrp
                  quanty = ls_service-quanty
                  quan = 'EA'

            ) )

   MAPPED DATA(mapped_resp)
   FAILED DATA(failed_resp)
   REPORTED  DATA(reported_resp).

  ENDMETHOD.

  METHOD package_date.
    DATA reported_patient LIKE LINE OF reported-zhims_i_ipd_pobill_hd_package.
    DATA failed_patient LIKE LINE OF failed-zhims_i_ipd_pobill_hd_package.

    READ ENTITIES OF zhims_i_ipd_pobill_hd_package IN LOCAL MODE
    ENTITY zhims_i_ipd_pobilladm_pkg_hdr
      ALL FIELDS
      WITH CORRESPONDING #( keys )
      RESULT DATA(head_entities)
      .
    READ ENTITIES OF zhims_i_ipd_pobill_hd_package IN LOCAL MODE
  ENTITY zhims_i_ipd_pobilladm_pkg_hdr BY \_srv
    ALL FIELDS
    WITH CORRESPONDING #( keys )
    RESULT DATA(entities)
    .
    DATA(error_label) = CONV string( '' ).
    DATA error_name TYPE sxco_ad_object_name.
    LOOP AT head_entities INTO DATA(head_entity).
      LOOP AT entities INTO DATA(entity).
        IF entity-pkgdate LT head_entity-dbillfrom OR entity-pkgdate GT head_entity-dbillto .


          failed_patient-%key-patient_id = head_entity-%key-patient_id.
          failed_patient-%key-adm_id     = head_entity-%key-adm_id.
*          reported_patient-%element-_srv-pkgdate = if_abap_behv=>mk-on.
          error_name =  entity-pkgdate.

          TRY.
              error_label = xco_cp_abap_repository=>object->dtel->for( |PKGDATE| )->content( )->get_heading_field_label(  )-text.
            CATCH cx_root.
              error_label = error_name.
          ENDTRY.
          DATA(pkgdate) = | { entity-pkgdate DATE = USER } |.

          reported_patient-%msg = new_message_with_text(
            severity = if_abap_behv_message=>severity-error
            text     = | { pkgdate } not in package date range| ).
          APPEND reported_patient  TO reported-zhims_i_ipd_pobill_hd_package.
          CLEAR: reported_patient.
          APPEND failed_patient TO failed-zhims_i_ipd_pobill_hd_package.
          CLEAR: failed_patient.

        ENDIF.

      ENDLOOP.
    ENDLOOP.
  ENDMETHOD.

ENDCLASS.
