CLASS lhc_ZHIMS_I_OPD_REFUND DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.
    CONSTANTS: Comm_Scenario TYPE if_com_management=>ty_cscn_id  VALUE 'ZCSCEN_API_HANDLE',
               service_id    TYPE if_com_management=>ty_cscn_outb_srv_id  VALUE 'ZOB_SALESORDER_REST',
               c_min TYPE i VALUE 800000000,
               c_max TYPE i VALUE 899999999.

    METHODS get_instance_authorizations FOR INSTANCE AUTHORIZATION
      IMPORTING keys REQUEST requested_authorizations FOR zhims_i_opd_refund RESULT result.

    METHODS sys_fields FOR DETERMINE ON MODIFY
      IMPORTING keys FOR zhims_i_opd_refund~sys_fields.
    METHODS returninvoice FOR DETERMINE ON SAVE
      IMPORTING keys FOR zhims_i_opd_refund~returninvoice.

*    METHODS createrefundno FOR DETERMINE ON MODIFY
*      IMPORTING keys FOR zhims_i_opd_refund~createrefundno.

    METHODS earlynumbering_create FOR NUMBERING
      IMPORTING entities FOR CREATE zhims_i_opd_refund.

    DATA: id_max TYPE i.

ENDCLASS.

CLASS lhc_ZHIMS_I_OPD_REFUND IMPLEMENTATION.

  METHOD get_instance_authorizations.
  ENDMETHOD.

  METHOD earlynumbering_create.

      SELECT SINGLE FROM zopd_refund FIELDS MAX( zrefundno )  INTO @DATA(id_max).
       SELECT SINGLE FROM zopd_refunddt Fields MAX( zrefundno ) INTO @DATA(id_max1) .
*
    LOOP AT entities INTO DATA(entity).
      IF id_max IS INITIAL.
        id_max = c_min.
      ELSE.
        IF id_max1 IS NOT INITIAL AND id_max1 GT id_max.
          id_max = id_max1.
          id_max += 1.
        ELSE.
          id_max += 1.
        ENDIF.
      ENDIF.
*
      entity-Zrefundno = id_max.
      APPEND CORRESPONDING #( entity ) TO mapped-zhims_i_opd_refund.

    ENDLOOP.
  ENDMETHOD.

  METHOD sys_fields.

  DATA: mapped_resp   TYPE RESPONSE FOR MAPPED zhims_i_opd_refund,
          failed_resp   TYPE RESPONSE FOR FAILED zhims_i_opd_refund,
          reported_resp TYPE RESPONSE FOR REPORTED zhims_i_opd_refund.

    DATA(sys_date) = cl_abap_context_info=>get_system_date( ).
    TRY.
        DATA(time_zone) = cl_abap_context_info=>get_user_time_zone( ).
      CATCH cx_abap_context_info_error.
        "handle exception
    ENDTRY.
    GET TIME STAMP FIELD DATA(systime).
    CONVERT TIME STAMP systime TIME ZONE time_zone INTO TIME DATA(systime_local).


    READ ENTITIES OF zhims_i_opd_refund IN LOCAL MODE
    ENTITY zhims_i_opd_refund  ALL FIELDS WITH
     CORRESPONDING #( keys )
    RESULT DATA(opd_rfnd)
     FAILED DATA(opd_rfnd_read_failed).


    MODIFY ENTITIES OF zhims_i_opd_refund IN LOCAL MODE
   ENTITY zhims_i_opd_refund

   UPDATE
   FIELDS ( zdate ztime ) WITH
     VALUE #( FOR rfnd IN opd_rfnd (

                   %key = rfnd-%key
                   %is_draft = rfnd-%is_draft
                   Zrefundno = rfnd-Zrefundno
                   Zbillno = rfnd-Zbillno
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

*  METHOD createRefundNo.
*
**     READ ENTITIES OF zhims_i_opd_refund IN LOCAL MODE
**    ENTITY zhims_i_opd_refund  ALL FIELDS WITH
**     CORRESPONDING #( keys )
**    RESULT DATA(opd_rfnd)
**     FAILED DATA(opd_rfnd_read_failed).
*
*
*      SELECT SINGLE FROM zopd_refund FIELDS MAX( zrefundno )  INTO @DATA(id_max).
*       SELECT SINGLE FROM zopd_refunddt Fields MAX( zrefundno ) INTO @DATA(id_max1) .
**
*    LOOP AT keys INTO DATA(entity).
*      IF id_max IS INITIAL.
*        id_max = c_min.
*      ELSE.
*        IF id_max1 IS NOT INITIAL AND id_max1 GT id_max.
*          id_max = id_max1.
*          id_max += 1.
*        ELSE.
*          id_max += 1.
*        ENDIF.
*      ENDIF.
**
*      entity-Zrefundno = id_max.
*      APPEND CORRESPONDING #( entity ) TO reported-zhims_i_opd_refund .
*   ENDLOOP.
*
**
**   MODIFY ENTITIES OF zhims_i_opd_refund IN LOCAL MODE
**   ENTITY zhims_i_opd_refund
**
**   UPDATE
**   FIELDS ( Zrefundno ) WITH
**     VALUE #( FOR rfnd IN opd_rfnd (
**
**                   %key = rfnd-%key
**                   %is_draft = rfnd-%is_draft
**                   Zbillno = rfnd-Zbillno
**                   Zrefundno = id_max
**
**                %control = VALUE #(
**
**                   Zrefundno    = if_abap_behv=>mk-on
**
**                  ) ) )
**
**    MAPPED DATA(mapped_data)
**    FAILED DATA(failed_data)
**    REPORTED DATA(reported_data).
*
*
**    SELECT SINGLE FROM zopd_refund Fields MAX( zrefundno ) INTO @DATA(id_max) .
**
**
**    IF id_max IS INITIAL OR id_max < c_min.
**      id_max = c_min.
**    ENDIF.
**
**    LOOP AT entities INTO DATA(entity).
**
**      id_max += 1.
***      IF id_max > c_max.
***        id_max = c_min.
***      ENDIF.
**      entity-zrefundno = id_max.
**      APPEND CORRESPONDING #( entity ) TO mapped-zhims_i_opd_refund.
*
**      SELECT SINGLE FROM zopd_refund FIELDS zrefundno WHERE zrefundno = @id_max INTO @DATA(existing_id) .
**      IF sy-subrc = 0.
**
**      ENDIF.
**      entity-zrefundno = id_max.
**      APPEND CORRESPONDING #( entity ) TO mapped-zhims_i_opd_refund.
**    ENDLOOP.
*  ENDMETHOD.

  METHOD ReturnInvoice.
      DATA(obj_so) = NEW zcl_so_api_handler(  ).
    DATA: ls_so_data TYPE zopd_bill_scom=>tys_a_sales_order_type.
    DATA: ls_item_data TYPE zopd_bill_scom=>tys_a_sales_order_item_type.
    DATA: lt_item_data TYPE TABLE OF zopd_bill_scom=>tys_a_sales_order_item_type.
    DATA: reported_so LIKE LINE OF reported-zhims_i_opd_refund.

    DATA(sys_date) = cl_abap_context_info=>get_system_date( ).
    TRY.
        DATA(time_zone) = cl_abap_context_info=>get_user_time_zone( ).
      CATCH cx_abap_context_info_error.
        "handle exception
    ENDTRY.
    GET TIME STAMP FIELD DATA(systime).
    CONVERT TIME STAMP systime TIME ZONE time_zone INTO TIME DATA(systime_local).
    READ ENTITIES OF zhims_i_opd_refund IN LOCAL MODE
    ENTITY zhims_i_opd_refund
    ALL FIELDS WITH CORRESPONDING #( keys ) RESULT DATA(lt_opb_refund).
*    ENTITY zhims_i_opd_refund BY \_child
*    ALL FIELDS WITH CORRESPONDING #( keys ) RESULT DATA(lt_clinic)
*        ENTITY zhims_i_opd_refund BY \_child1 " Service
*    ALL FIELDS WITH CORRESPONDING #( keys ) RESULT DATA(lt_service).

    DATA(lv_uhid) = lt_opb_refund[ 1 ]-zpatientid.
    SELECT SINGLE zloc_detl FROM zpatient_reg WHERE customerid = @lv_uhid
    INTO @DATA(lv_location).
    SELECT SINGLE * FROM zbp_masterdata WHERE location = @lv_location AND role = 'CRM000' AND distchannel = 'OP'
    INTO @DATA(ls_bp_sales).
    SELECT SINGLE * FROM zbp_masterdata WHERE location = @lv_location AND role = 'FLCU00'
    INTO @DATA(ls_bp_company).
    LOOP AT lt_opb_refund ASSIGNING FIELD-SYMBOL(<fs_hdr>).
      ls_so_data-sales_order_type = 'OR'.
      ls_so_data-sales_organization = ls_bp_sales-salesorg.
      ls_so_data-distribution_channel = ls_bp_sales-distchannel.
      ls_so_data-organization_division = ls_bp_sales-division.
      ls_so_data-sold_to_party = <fs_hdr>-zpatientid.
      ls_so_data-sales_order_date = CONV datn( sys_date ).
      ls_so_data-purchase_order_by_customer = <fs_hdr>-Zbillno.
      ls_so_data-customer_purchase_order_da = CONV datn( sys_date ).
      ls_so_data-pricing_date = CONV datn( sys_date ).
*      ls_so_data-billing_plan = '90'.
*      ls_so_data-customer_account_assignmen = ls_bp_sales-accassgngrpcus.
*      ls_so_data-shipping_condition = ls_bp_sales-shipcondn.
      ls_so_data-requested_delivery_date = CONV datn( sys_date ).
      ls_so_data-transaction_currency = 'INR'.

    ENDLOOP.


*    DATA: lv_item LIKE ls_item_data-sales_order_item.
*    DATA: lv_item_int TYPE i.
*    lv_item_int = 1.
*    LOOP AT lt_service ASSIGNING FIELD-SYMBOL(<fs_ser>).
*      DATA(lv_ser) = CONV i( <fs_ser>-slno ) * 10.
*      DATA(lv_ser_c) = |{ lv_ser }|.
*      ls_item_data-sales_order_item        = lv_ser_c.
*      ls_item_data-material                = <fs_ser>-sermatnr.
*      ls_item_data-pricing_date            = CONV datn( sys_date ).
*      ls_item_data-requested_quantity      = <fs_ser>-quanty.
*      ls_item_data-requested_quantity_unit = <fs_ser>-quan.
*      ls_item_data-material_group          = <fs_ser>-sermtart.
*      ls_item_data-billing_document_date   = CONV datn( sys_date ).
*      ls_item_data-production_plant          = ls_bp_sales-salesorg.
*      ls_item_data-profit_center           = '2010101100'.
*
*      APPEND ls_item_data TO lt_item_data.
*      CLEAR: ls_item_data, lv_item.
*    ENDLOOP.
*    LOOP AT lt_clinic ASSIGNING FIELD-SYMBOL(<fs_itm>).
*      lv_item =  lv_item_int * 10 .
*      ls_item_data-sales_order_item = lv_item .
*      ls_item_data-material              = <fs_itm>-book_cat .
*      ls_item_data-pricing_date          = CONV datn( <fs_itm>-book_date ).
*      ls_item_data-requested_quantity    = '1'  .
*      ls_item_data-requested_quantity_unit = 'EA'  .
*      ls_item_data-order_quantity_unit     = 'EA'   .
*      ls_item_data-order_quantity_sapunit  = 'EA'    .
*      ls_item_data-order_quantity_isounit  = 'EA'     .
*      ls_item_data-original_plant          = 'KL01'   .
*      APPEND ls_item_data TO lt_item_data.
*      CLEAR: ls_item_data, lv_item.
*      lv_item_int += 1.
*    ENDLOOP.

    TRY.
        DATA(ls_response) = obj_so->socreate( ls_so_data = ls_so_data
                          lt_item_data = lt_item_data
         ).
        reported_so-%msg = new_message_with_text(
                           severity = if_abap_behv_message=>severity-success
                           text = |Sales order { ls_response-sales_order } has been created.| ).
        APPEND reported_so TO reported-zhims_i_opd_refund.
        CLEAR reported_so.
      CATCH cx_static_check INTO DATA(lx_static).
        "handle exception
    ENDTRY.


    DATA:
      ls_price_data   TYPE zopd_bill_scom=>tys_a_sales_order_item_pr_el_2,
      lo_http_client  TYPE REF TO if_web_http_client,
      lo_client_proxy TYPE REF TO /iwbep/if_cp_client_proxy,
      lo_request      TYPE REF TO /iwbep/if_cp_request_create,
      lo_response     TYPE REF TO /iwbep/if_cp_response_create.


    TRY.
        " Create http client
        TRY.
            DATA(lo_destination) = cl_http_destination_provider=>create_by_comm_arrangement(
                                                         comm_scenario  = comm_scenario
                                                         service_id = service_id
                                                        ).
          CATCH cx_http_dest_provider_error.
            "handle exception
        ENDTRY.
        lo_http_client = cl_web_http_client_manager=>create_by_http_destination( lo_destination ).
        lo_client_proxy = /iwbep/cl_cp_factory_remote=>create_v2_remote_proxy(
          EXPORTING
             is_proxy_model_key       = VALUE #( repository_id       = 'DEFAULT'
                                                 proxy_model_id      = 'ZOPD_BILL_SCOM'
                                                 proxy_model_version = '0001' )
            io_http_client             = lo_http_client
            iv_relative_service_root   = '' ).

        ASSERT lo_http_client IS BOUND.
*data(item) = ls_response-to_item.
*        IF ls_response IS NOT INITIAL.
*          LOOP AT lt_service ASSIGNING FIELD-SYMBOL(<fs_sevice>).
** Prepare business data
*            DATA(lv_ser2) = CONV i( <fs_sevice>-slno ) * 10.
*            DATA(lv_ser_c2) = |{ lv_ser2 }|.
*            ls_price_data = VALUE #(
*                      sales_order                 = ls_response-sales_order
*                      sales_order_item            = lv_ser_c2
*                      pricing_procedure_step      = '10'
*                      condition_type              = 'PPR0'
*                      condition_rate_value            = <fs_sevice>-charge
*                      condition_currency          = 'INR'
**                      condition_quantity          = '1'
*                      condition_quantity_unit     = 'EA'
*                      transaction_currency        = 'INR'
*                      ).
*
*            " Navigate to the resource and create a request for the create operation
*            lo_request = lo_client_proxy->create_resource_for_entity_set( 'A_SALES_ORDER_ITEM_PR_ELEM' )->create_request_for_create( ).
*
*            " Set the business data for the created entity
*            lo_request->set_business_data( ls_price_data ).
*            lo_response = lo_request->execute( ).
*            CLEAR: ls_price_data.
*            ls_price_data = VALUE #(
*                  sales_order                 = ls_response-sales_order
*                  sales_order_item            = lv_ser_c2
*                  pricing_procedure_step      = '30'
*                  condition_type              = 'YK07'
*                  condition_rate_value        = <fs_sevice>-disc
*                  condition_currency          = 'INR'
**                  condition_quantity          =
*                  condition_quantity_unit     = 'EA'
*                  transaction_currency        = 'INR'
*                  ).
*
*            " Navigate to the resource and create a request for the create operation
*            lo_request = lo_client_proxy->create_resource_for_entity_set( 'A_SALES_ORDER_ITEM_PR_ELEM' )->create_request_for_create( ).
*            lo_request->set_business_data( ls_price_data ).
*            lo_response = lo_request->execute( ).
*            CLEAR: ls_price_data.
*          ENDLOOP.
*        ENDIF.
        DATA(obj_invoice) = NEW zcl_inv_api_handler(  ).
        TRY.
            obj_invoice->createinvoice( lv_sales_order = ls_response-sales_order ).
            reported_so-%msg = new_message_with_text(
                   severity = if_abap_behv_message=>severity-success
                   text = |Invoice  has been created.| ).
            APPEND reported_so TO reported-zhims_i_opd_refund.
          CATCH cx_static_check.
            "handle exception
        ENDTRY.

      CATCH /iwbep/cx_cp_remote INTO DATA(lx_remote).
        " Handle remote Exception
        " It contains details about the problems of your http(s) connection


      CATCH /iwbep/cx_gateway INTO DATA(lx_gateway).
        " Handle Exception

      CATCH cx_web_http_client_error INTO DATA(lx_web_http_client_error).
        " Handle Exception
        RAISE SHORTDUMP lx_web_http_client_error.

    ENDTRY.
  ENDMETHOD.

ENDCLASS.
