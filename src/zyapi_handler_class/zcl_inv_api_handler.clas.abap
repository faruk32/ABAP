CLASS zcl_inv_api_handler DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.
    INTERFACES : if_oo_adt_classrun.
    TYPES: tt_item_create TYPE STANDARD TABLE OF zopd_bill_scom=>tys_a_sales_order_item_type WITH NON-UNIQUE
       DEFAULT KEY.

    METHODS: createinvoice
      IMPORTING lv_sales_order TYPE vbeln
      RAISING   cx_static_check.
*                lt_item           TYPE tt_item_create.
  PROTECTED SECTION.
  PRIVATE SECTION.
    CONSTANTS: comm_scenario TYPE if_com_management=>ty_cscn_id  VALUE 'ZCSCEN_API_HANDLE',
               service_id    TYPE if_com_management=>ty_cscn_outb_srv_id  VALUE 'ZOB_SALESORDER_REST'.
ENDCLASS.



CLASS ZCL_INV_API_HANDLER IMPLEMENTATION.


  METHOD createinvoice.

*    MODIFY ENTITIES OF i_billingdocumenttp
*               ENTITY billingdocument
*               EXECUTE createfromsddocument AUTO FILL CID
*               WITH VALUE #(
*               ( %param = VALUE #( _reference = VALUE #( (
*                 sddocument = lv_sales_order
*                 %control   = VALUE #( sddocument = if_abap_behv=>mk-on ) ) )
*                            %control   = VALUE #( _reference = if_abap_behv=>mk-on ) )
*
*                                           ) )
*               RESULT DATA(lt_result_modify)
*               FAILED DATA(ls_failed_modify)
*               REPORTED DATA(ls_reported_modify).




    MODIFY ENTITIES OF i_billingdocumenttp
               ENTITY billingdocument
               EXECUTE createfromsddocument AUTO FILL CID
               WITH VALUE #(
                   ( %param = VALUE #( _reference = VALUE #( (
                     sddocument = lv_sales_order
                     %control   = VALUE #( sddocument = if_abap_behv=>mk-on ) ) )
                     %control   = VALUE #( _reference = if_abap_behv=>mk-on ) ) ) )

               RESULT DATA(lt_result)
               FAILED DATA(ls_failed)
               REPORTED DATA(ls_reported).
*    COMMIT ENTITIES BEGIN
*               RESPONSE OF I_BillingDocumentTP
*               FAILED   DATA(ls_failed_commit)
*               REPORTED DATA(ls_reported_commit).
*
*    CONVERT KEY OF I_BillingDocumentTP FROM lt_result_modify[ 1 ]-%param-%pid TO DATA(ls_billingdocument).
*
*    COMMIT ENTITIES END.

  ENDMETHOD.


  METHOD if_oo_adt_classrun~main.
*    DATA: ls_invoice_header TYPE zopd_bill_scom=>tys_a_sales_order_type,
*          lt_item           TYPE tt_item_create.
*    TRY.
*        CALL METHOD createinvoice( lv_sales_order = '0080000078' ). "ls_invoice_header lt_item = lt_item ).
*      CATCH cx_static_check.
*        "handle exception
*    ENDTRY.
*    out->write( 'done' ).

    DATA: lv_slor TYPE vbeln VALUE '0000000115'.



    MODIFY ENTITIES OF i_billingdocumenttp
               ENTITY billingdocument
               EXECUTE createfromsddocument AUTO FILL CID
               WITH VALUE #(
                   ( %param = VALUE #( _reference = VALUE #( (
                     sddocument = lv_slor
                     %control   = VALUE #( sddocument = if_abap_behv=>mk-on ) ) )
                     %control   = VALUE #( _reference = if_abap_behv=>mk-on ) ) ) )

               RESULT DATA(lt_result)
               FAILED DATA(ls_failed)
               REPORTED DATA(ls_reported).

*    COMMIT ENTITIES BEGIN
*               RESPONSE OF i_billingdocumenttp
*               FAILED   DATA(ls_failed_commit)
*               REPORTED DATA(ls_reported_commit).

*    CONVERT KEY OF I_BillingDocumentTP FROM lt_result_modify[ 1 ]-%param-%pid TO DATA(ls_billingdocument).

*    COMMIT ENTITIES END.

  ENDMETHOD.
ENDCLASS.
