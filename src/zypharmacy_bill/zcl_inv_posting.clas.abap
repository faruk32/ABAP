CLASS zcl_inv_posting DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.

    METHODS: inv_create
      IMPORTING ls_inv_data   TYPE ypharmacy_bill_scom=>tys_a_outb_delivery_header_typ
      RETURNING VALUE(result) TYPE string
      RAISING   cx_static_check.


  PROTECTED SECTION.
  PRIVATE SECTION.
ENDCLASS.



CLASS ZCL_INV_POSTING IMPLEMENTATION.


  METHOD inv_create. "  "


    CONCATENATE '00' ls_inv_data-delivery_document INTO DATA(lv_deliverydoc).

    MODIFY ENTITIES OF i_billingdocumenttp
               ENTITY billingdocument
               EXECUTE createfromsddocument AUTO FILL CID
               WITH VALUE #(
               ( %param = VALUE #( _reference = VALUE #( (
                 sddocument = lv_deliverydoc
*                 %control   = VALUE #( SDDocument = if_abap_behv=>mk-on ) )
*               ( SDDocument = lv_sales_order
                 %control   = VALUE #( sddocument = if_abap_behv=>mk-on ) ) )
                            %control   = VALUE #( _reference = if_abap_behv=>mk-on ) )

                                           ) )
               RESULT DATA(lt_result_modify)
               FAILED DATA(ls_failed_modify)
               REPORTED DATA(ls_reported_modify).
*    COMMIT ENTITIES BEGIN
*               RESPONSE OF i_billingdocumenttp
*               FAILED   DATA(ls_failed_commit)
*               REPORTED DATA(ls_reported_commit).
*
*    CONVERT KEY OF i_billingdocumenttp FROM lt_result_modify[ 1 ]-%param-%pid TO DATA(ls_billingdocument).
*
*    COMMIT ENTITIES END.

*        result = ls_billingdocument.

  ENDMETHOD.
ENDCLASS.
