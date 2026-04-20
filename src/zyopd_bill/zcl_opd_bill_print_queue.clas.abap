CLASS zcl_opd_bill_print_queue DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.

    INTERFACES if_oo_adt_classrun .
    METHODS: print_queue
      IMPORTING
        ls_output2    TYPE xstring
        xdp_template2 TYPE xstring.


    DATA: ls_output3    TYPE xstring,
          xdp_template3 TYPE xstring.

  PROTECTED SECTION.
  PRIVATE SECTION.



ENDCLASS.



CLASS ZCL_OPD_BILL_PRINT_QUEUE IMPLEMENTATION.


  METHOD if_oo_adt_classrun~main.
    DATA: lv_ex_output TYPE xstring.
*    CALL METHOD print_queue( ls_output2 = ls_output3 xdp_template2 = xdp_template3 ).

*    SELECT SINGLE data From zopd_print_queue WHERE id = 'B' INTO @lv_ex_output.
*
*    IMPORT ls_output = ls_output3 FROM DATA BUFFER lv_ex_output.
    TRY.
        cl_fp_ads_util=>render_4_pq(
          EXPORTING
            iv_locale       = 'en_US'
            iv_pq_name      = 'PRINT_QUEUE'
            iv_xml_data     = ls_output3
            iv_xdp_layout   = xdp_template3
            is_options      = VALUE #(
              trace_level = 4 "Use 0 in production environment
            )
          IMPORTING
            ev_trace_string = DATA(lv_trace)
            ev_pdl          = DATA(lv_pdf)
        ).

      CATCH cx_fp_ads_util.

    ENDTRY.

*    DATA(lv_qitem_data) = cl_print_queue_utils=>create_queue_itemid(  ).

    TRY.
        DATA(lv_qitem_id) = cl_system_uuid=>create_uuid_c32_static( ).
      CATCH cx_uuid_error.
        "handle exception
    ENDTRY.

    cl_print_queue_utils=>create_queue_item_by_data(
      iv_itemid = lv_qitem_id
      iv_qname = 'PRINT_QUEUE'
      iv_print_data = lv_pdf
      iv_name_of_main_doc = 'OPD BILL'
    ).



  ENDMETHOD.


  METHOD print_queue.
*    TRY.
*        cl_fp_ads_util=>render_4_pq(
*          EXPORTING
*            iv_locale       = 'en_US'
*            iv_pq_name      = 'PRINT_QUEUE'
*            iv_xml_data     = ls_output2
*            iv_xdp_layout   = xdp_template2
*            is_options      = VALUE #(
*              trace_level = 4 "Use 0 in production environment
*            )
*          IMPORTING
*            ev_trace_string = DATA(lv_trace)
*            ev_pdl          = DATA(lv_pdf)
*        ).
*
*      CATCH cx_fp_ads_util.
*
*    ENDTRY.
*
**    DATA(lv_qitem_data) = cl_print_queue_utils=>create_queue_itemid(  ).
*    cl_print_queue_utils=>create_queue_item_by_data(
**      iv_itemid = lv_qitem_data
*      iv_qname = 'PRINT_QUEUE'
*      iv_print_data = lv_pdf
*      iv_name_of_main_doc = 'OPD BILL'
*    ).

    ls_output3 = ls_output2.
    xdp_template3 = xdp_template2.
  ENDMETHOD.
ENDCLASS.
