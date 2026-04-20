CLASS zcl_extract_salesarea DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.
    INTERFACES if_oo_adt_classrun.
  PROTECTED SECTION.
  PRIVATE SECTION.
ENDCLASS.



CLASS ZCL_EXTRACT_SALESAREA IMPLEMENTATION.


  METHOD if_oo_adt_classrun~main.

    DATA:
      ls_business_data TYPE zpatient_reg_scom=>tys_a_customer_sales_area_type,
      lo_http_client   TYPE REF TO if_web_http_client,
      lo_client_proxy  TYPE REF TO /iwbep/if_cp_client_proxy,
      lo_request       TYPE REF TO /iwbep/if_cp_request_create,
      lo_response      TYPE REF TO /iwbep/if_cp_response_create.


    TRY.
        " Create http client
DATA(lo_destination) = cl_http_destination_provider=>create_by_comm_arrangement(
                                             comm_scenario  = 'ZTEST'
                                             ).
lo_http_client = cl_web_http_client_manager=>create_by_http_destination( lo_destination ).
        lo_client_proxy = /iwbep/cl_cp_factory_remote=>create_v2_remote_proxy(
          EXPORTING
             is_proxy_model_key       = VALUE #( repository_id       = 'DEFAULT'
                                                 proxy_model_id      = 'ZPATIENT_REG_SCOM'
                                                 proxy_model_version = '0001' )
            io_http_client             = lo_http_client
            iv_relative_service_root   = '' ).

        ASSERT lo_http_client IS BOUND.


* Prepare business data
        ls_business_data = VALUE #(
                  customer                    = '14041'
                  sales_organization          = 'KL01'
                  distribution_channel        = 'IP'
                  division                    = 'IP'
*                  account_by_customer         = 'AccountByCustomer'
*                  authorization_group         = 'AuthorizationGroup'
*                  billing_is_blocked_for_cus  = 'BillingIsBlockedForCus'
*                  complete_delivery_is_defin  = abap_true
*                  credit_control_area         = 'CreditControlArea'
                  currency                    = 'INR'
*                  cust_is_rlvt_for_settlmt_m  = abap_true
*                  customer_abcclassification  = 'CustomerAbcclassification'
*                  customer_account_assignmen  = 'CustomerAccountAssignmen'
*                  customer_group              = 'CustomerGroup'
*                  customer_is_rebate_relevan  = abap_true
*                  customer_payment_terms      = 'CustomerPaymentTerms'
*                  customer_price_group        = 'CustomerPriceGroup'
*                  customer_pricing_procedure  = 'CustomerPricingProcedure'
*                  cust_prod_proposal_procedu  = 'CustProdProposalProcedu'
*                  delivery_is_blocked_for_cu  = 'DeliveryIsBlockedForCu'
*                  delivery_priority           = 'DeliveryPriority'
*                  incoterms_classification    = 'IncotermsClassification'
*                  incoterms_location_2        = 'IncotermsLocation2'
*                  incoterms_version           = 'IncotermsVersion'
*                  incoterms_location_1        = 'IncotermsLocation1'
*                  incoterms_sup_chn_loc_1_ad  = '11112222333344445555666677778888'
*                  incoterms_sup_chn_loc_2_ad  = '11112222333344445555666677778888'
*                  incoterms_sup_chn_dvtg_loc  = '11112222333344445555666677778888'
*                  deletion_indicator          = abap_true
*                  incoterms_transfer_locatio  = 'IncotermsTransferLocatio'
*                  insp_sbst_has_no_time_or_q  = abap_true
*                  invoice_date                = 'InvoiceDate'
*                  item_order_probability_in   = 'ItemOrderProbabilityIn'
*                  manual_invoice_maint_is_re  = abap_true
*                  max_nmbr_of_partial_delive  = '1'
*                  order_combination_is_allow  = abap_true
*                  order_is_blocked_for_custo  = 'OrderIsBlockedForCusto'
*                  overdeliv_tolrtd_lmt_ratio  = '1'
*                  partial_delivery_is_allowe  = 'PartialDeliveryIsAllowe'
*                  price_list_type             = 'PriceListType'
*                  product_unit_group          = 'ProductUnitGroup'
*                  proof_of_delivery_time_val  = '1'
*                  sales_group                 = 'SalesGroup'
*                  sales_item_proposal         = 'SalesItemProposal'
*                  sales_office                = 'SalesOffice'
*                  shipping_condition          = 'ShippingCondition'
*                  sls_doc_is_rlvt_for_proof   = abap_true
*                  sls_unlmtd_ovrdeliv_is_all  = abap_true
*                  supplying_plant             = 'SupplyingPlant'
*                  sales_district              = 'SalesDistrict'
*                  underdeliv_tolrtd_lmt_rati  = '1'
*                  invoice_list_schedule       = 'InvoiceListSchedule'
*                  exchange_rate_type          = 'ExchangeRateType'
*                  additional_customer_group   = 'AdditionalCustomerGroup'
*                  additional_customer_grou_2  = 'AdditionalCustomerGrou2'
*                  additional_customer_grou_3  = 'AdditionalCustomerGrou3'
*                  additional_customer_grou_4  = 'AdditionalCustomerGrou4'
*                  additional_customer_grou_5  = 'AdditionalCustomerGrou5'
*                  payment_guarantee_procedur  = 'PaymentGuaranteeProcedur'
*                  customer_account_group      = 'CustomerAccountGroup'
                   ).

        " Navigate to the resource and create a request for the create operation
        lo_request = lo_client_proxy->create_resource_for_entity_set( 'A_CUSTOMER_SALES_AREA' )->create_request_for_create( ).

        " Set the business data for the created entity
        lo_request->set_business_data( ls_business_data ).

        " Execute the request
        lo_response = lo_request->execute( ).

        " Get the after image
*lo_response->get_business_data( IMPORTING es_business_data = ls_business_data ).

      CATCH /iwbep/cx_cp_remote INTO DATA(lx_remote).
        " Handle remote Exception
        " It contains details about the problems of your http(s) connection


      CATCH /iwbep/cx_gateway INTO DATA(lx_gateway).
        " Handle Exception

      CATCH cx_web_http_client_error INTO DATA(lx_web_http_client_error).
        " Handle Exception
        RAISE SHORTDUMP lx_web_http_client_error.

      CATCH cx_http_dest_provider_error.
        "handle exception
    ENDTRY.
  ENDMETHOD.
ENDCLASS.
