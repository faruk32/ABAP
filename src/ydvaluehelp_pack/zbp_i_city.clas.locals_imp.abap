CLASS lhc_ZI_CITY DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.

    METHODS get_instance_authorizations FOR INSTANCE AUTHORIZATION
      IMPORTING keys REQUEST requested_authorizations FOR zi_city RESULT result.
    METHODS uploadexcel FOR MODIFY
      IMPORTING keys FOR ACTION zi_city~uploadexcel.
*    METHODS earlynumbering_create FOR NUMBERING
*      IMPORTING entities FOR CREATE zi_city.
**********************************************************************
ENDCLASS.

CLASS lhc_ZI_CITY IMPLEMENTATION.

  METHOD get_instance_authorizations.
  ENDMETHOD.

  METHOD UploadExcel.
    DATA : reported_address LIKE LINE OF reported-zi_city.
    TYPES: BEGIN OF ty_pat_add,
             Slno      TYPE zser_req_no,
             City      TYPE zcity,
             Contry    TYPE zcountry,
             Postation TYPE zpooffice,
             Poofice   TYPE zpooffice,
             State     TYPE zstate,
             Pincode   TYPE zpin_code,
*             zcreatedby       TYPE c LENGTH 50,
*             zcreatedat      TYPE c LENGTH 50,
*             zchngdby        TYPE c LENGTH 50,
*             zlastchanged    TYPE c LENGTH 50,
           END OF ty_pat_add.

    DATA lt_pat_add_excel TYPE TABLE FOR CREATE zi_city.
    DATA ls_pat_add_excel LIKE LINE OF lt_pat_add_excel.
    DATA: lt_pat_add TYPE TABLE OF ty_pat_add.


    READ TABLE keys ASSIGNING FIELD-SYMBOL(<ls_keys>) INDEX 1.
    IF sy-subrc = 0.
      DATA(lv_filecontent) = <ls_keys>-%param-filecontent.
*      DATA(lv_process) = <ls_keys>-%param-process.
      " LV_FILECONTENT must be populated  with the  complete file content of the .XLSX file
      DATA(lo_read_access) = xco_cp_xlsx=>document->for_file_content( lv_filecontent )->read_access( ).

      " Read Access for the worksheet at position 1 i.e the first  worksheet in the workbook.

*      DATA(lo_worksheet) = lo_read_access->get_workbook( )->worksheet->at_position( 1 ).
      DATA(lo_lt_pat_add_ws) = lo_read_access->get_workbook( )->worksheet->for_name( 'Address' ).

      DATA(lo_selection_pattern) =  xco_cp_xlsx_selection=>pattern_builder->simple_from_to(
                                    )->from_column( xco_cp_xlsx=>coordinate->for_alphabetic_value( 'A' )
                                    )->to_column( xco_cp_xlsx=>coordinate->for_alphabetic_value( 'AZ' )
                                    )->from_row( xco_cp_xlsx=>coordinate->for_numeric_value( 2 )
                                    )->get_pattern(  ).

      lo_lt_pat_add_ws->select( lo_selection_pattern )->row_stream( )->operation->write_to( REF #( lt_pat_add ) )->if_xco_xlsx_ra_operation~execute( ).
*      DELETE ADJACENT DUPLICATES FROM lt_pat_add.
      LOOP AT lt_pat_add ASSIGNING FIELD-SYMBOL(<fs_pat_add>).
*        DATA(fromdate) = convert_date( <fs_phar_approv>-fromdt ).
*        DATA(todate) = convert_date( <fs_phar_approv>-todt ).
*        DATA(lv_matnr) = |{ <fs_phar_approv>-material ALPHA = IN }|.

        ls_pat_add_excel-%cid = <fs_pat_add>-slno .
        ls_pat_add_excel-%key-SlNo =  <fs_pat_add>-slno .
        ls_pat_add_excel-City     = <fs_pat_add>-city.
        ls_pat_add_excel-Contry   = <fs_pat_add>-contry.
        ls_pat_add_excel-PoStation = <fs_pat_add>-postation.
        ls_pat_add_excel-Pooffice = <fs_pat_add>-poofice.
        ls_pat_add_excel-State = <fs_pat_add>-state.
        ls_pat_add_excel-Pincode     = <fs_pat_add>-pincode.

        APPEND ls_pat_add_excel TO lt_pat_add_excel.
        CLEAR: ls_pat_add_excel.
      ENDLOOP.

      MODIFY ENTITIES OF zi_city IN LOCAL MODE
      ENTITY zi_city
      CREATE FIELDS (  SlNo
                       City
                       Contry
                       PoStation
                       Pooffice
                       State
                       Pincode
                          ) WITH lt_pat_add_excel

      MAPPED DATA(lt_mapped_mu)
      FAILED DATA(lt_failed_mu)
      REPORTED DATA(lt_reported_mu).
      IF lt_mapped_mu IS INITIAL AND lt_failed_mu IS INITIAL AND lt_reported_mu IS INITIAL.
        reported_address-%msg = new_message_with_text(
                      severity = if_abap_behv_message=>severity-information
                      text     = |Uploaded Successful!!!!!!!!!!!!| ).
        APPEND reported_address  TO reported-zi_city.
        CLEAR: reported_address.
      ENDIF.
      CLEAR: lt_pat_add_excel.

    ENDIF.
  ENDMETHOD.

*  METHOD earlynumbering_create.
*  ENDMETHOD.

ENDCLASS.
