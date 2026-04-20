CLASS lsc_zhims_i_zbm_pharapp DEFINITION INHERITING FROM cl_abap_behavior_saver.

  PROTECTED SECTION.

    METHODS save_modified REDEFINITION.

ENDCLASS.

CLASS lsc_zhims_i_zbm_pharapp IMPLEMENTATION.

  METHOD save_modified.

    """"""""""""""""""""""""""""" Start of: LOG Generation | Pritam Chattopadhyay """""""""""""""""""""""""""

    " Internal tables and work areas
    DATA: lt_zbm_pharapp TYPE STANDARD TABLE OF zbm_pharapp,
          lt_phar_log    TYPE STANDARD TABLE OF zbm_phar_log,
          ls_phar_log    TYPE zbm_phar_log.

    " For timestamp
    DATA: ztime TYPE tzntstmps.

    " Variables for Number Range Object
    DATA: lv_object            TYPE c LENGTH 10 VALUE 'ZNR_BPHLOG',
          lv_interval          TYPE c LENGTH 2 VALUE '1',
          lv_quantity          TYPE n LENGTH 20 VALUE '1',
          lv_year              TYPE n LENGTH 4 VALUE 2025,
          lv_number            TYPE n LENGTH 20,
          lv_returned_quantity TYPE n LENGTH 20.

    " Number Range instance
    DATA lo_get_number TYPE REF TO cl_numberrange_buffer.
    lo_get_number = cl_numberrange_buffer=>get_instance( ).

    "---------------------- CREATE ------------------------
    IF create-zhims_i_zbm_pharapp IS NOT INITIAL.

      lt_zbm_pharapp = CORRESPONDING #( create-zhims_i_zbm_pharapp
                                        MAPPING
                                        material        = material
                                        payercat        = payercat
                                        payer           = payer
                                        location        = Location
                                        payername       = payername
                                        rate            = rate
                                        approved        = approved
                                        fromdt          = fromdt
                                        todt            = todt
                                        zcreatedby      = zcreatedby
                                        zcreatedat      = zcreatedat
                                        zchngdby        = zchngdby
                                        zlcllastchanged = zlcllastchanged
                                        zlastchanged    = zlastchanged ).

      TRY.
          lo_get_number->if_numberrange_buffer~number_get_main_memory(
            EXPORTING iv_object   = |{ lv_object }|
                      iv_interval = lv_interval
                      iv_quantity = lv_quantity
            IMPORTING ev_number   = lv_number
                      ev_returned_quantity = lv_returned_quantity ).
          SHIFT lv_number LEFT DELETING LEADING '0'.
        CATCH cx_number_ranges INTO DATA(lx_nr_error_create).
      ENDTRY.

      LOOP AT lt_zbm_pharapp INTO DATA(ls_pharapp_create).
        GET TIME STAMP FIELD ztime.
        CLEAR ls_phar_log.
        MOVE-CORRESPONDING ls_pharapp_create TO ls_phar_log.
        ls_phar_log-logid              = lv_number.
        ls_phar_log-zchangedby         = sy-uname.
        ls_phar_log-zchangeat          = ztime.
        ls_phar_log-changing_operation = 'CREATE'.
        APPEND ls_phar_log TO lt_phar_log.
      ENDLOOP.

      IF lt_phar_log IS NOT INITIAL.
        INSERT zbm_phar_log FROM TABLE @lt_phar_log.
      ENDIF.

    ENDIF.

    "---------------------- UPDATE ------------------------
    IF update-zhims_i_zbm_pharapp IS NOT INITIAL.

      lt_zbm_pharapp = CORRESPONDING #( update-zhims_i_zbm_pharapp
                                        MAPPING
                                        material        = material
                                        payercat        = payercat
                                        payer           = payer
                                        location        = Location
                                        payername       = payername
                                        rate            = rate
                                        approved        = approved
                                        fromdt          = fromdt
                                        todt            = todt
                                        zcreatedby      = zcreatedby
                                        zcreatedat      = zcreatedat
                                        zchngdby        = zchngdby
                                        zlcllastchanged = zlcllastchanged
                                        zlastchanged    = zlastchanged ).

      TRY.
          lo_get_number->if_numberrange_buffer~number_get_main_memory(
            EXPORTING iv_object   = |{ lv_object }|
                      iv_interval = lv_interval
                      iv_quantity = lv_quantity
            IMPORTING ev_number   = lv_number
                      ev_returned_quantity = lv_returned_quantity ).
          SHIFT lv_number LEFT DELETING LEADING '0'.
        CATCH cx_number_ranges INTO DATA(lx_nr_error_upd).
      ENDTRY.

      LOOP AT lt_zbm_pharapp INTO DATA(ls_pharapp_upd).
        GET TIME STAMP FIELD ztime.
        CLEAR ls_phar_log.
        MOVE-CORRESPONDING ls_pharapp_upd TO ls_phar_log.
        ls_phar_log-logid              = lv_number.
        ls_phar_log-zchangedby         = sy-uname.
        ls_phar_log-zchangeat          = ztime.
        ls_phar_log-changing_operation = 'UPDATE'.
        APPEND ls_phar_log TO lt_phar_log.
      ENDLOOP.

      IF lt_phar_log IS NOT INITIAL.
        INSERT zbm_phar_log FROM TABLE @lt_phar_log.
      ENDIF.

    ENDIF.

    "---------------------- DELETE ------------------------
    IF delete-zhims_i_zbm_pharapp IS NOT INITIAL.

      lt_zbm_pharapp = CORRESPONDING #( delete-zhims_i_zbm_pharapp
                                        MAPPING
                                        material        = material
                                        payercat        = payercat
                                        payer           = payer
                                        location        = Location
*                                        payername       = payername
*                                        rate            = rate
*                                        approved        = approved
*                                        fromdt          = fromdt
*                                        todt            = todt
*                                        zcreatedby      = zcreatedby
*                                        zcreatedat      = zcreatedat
*                                        zchngdby        = zchngdby
*                                        zlcllastchanged = zlcllastchanged
*                                        zlastchanged    = zlastchanged
                                        ).

      TRY.
          lo_get_number->if_numberrange_buffer~number_get_main_memory(
            EXPORTING iv_object   = |{ lv_object }|
                      iv_interval = lv_interval
                      iv_quantity = lv_quantity
            IMPORTING ev_number   = lv_number
                      ev_returned_quantity = lv_returned_quantity ).
          SHIFT lv_number LEFT DELETING LEADING '0'.
        CATCH cx_number_ranges INTO DATA(lx_nr_error_del).
      ENDTRY.

      LOOP AT lt_zbm_pharapp INTO DATA(ls_pharapp_del).
        GET TIME STAMP FIELD ztime.
        CLEAR ls_phar_log.
        MOVE-CORRESPONDING ls_pharapp_del TO ls_phar_log.
        ls_phar_log-logid              = lv_number.
        ls_phar_log-zchangedby         = sy-uname.
        ls_phar_log-zchangeat          = ztime.
        ls_phar_log-changing_operation = 'DELETE'.
        APPEND ls_phar_log TO lt_phar_log.
      ENDLOOP.

      IF lt_phar_log IS NOT INITIAL.
        INSERT zbm_phar_log FROM TABLE @lt_phar_log.
      ENDIF.

    ENDIF.

    """"""""""""""""""""""""""""" End of: LOG Generation | Pritam Chattopadhyay """""""""""""""""""""""""""

  ENDMETHOD.

ENDCLASS.

CLASS lhc_zhims_i_zbm_pharapp DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.

    METHODS get_instance_authorizations FOR INSTANCE AUTHORIZATION
      IMPORTING keys REQUEST requested_authorizations FOR zhims_i_zbm_pharapp RESULT result.
    METHODS setvaliddate FOR DETERMINE ON SAVE
      IMPORTING keys FOR zhims_i_zbm_pharapp~setvaliddate.
    METHODS uploadexcel FOR MODIFY
      IMPORTING keys FOR ACTION zhims_i_zbm_pharapp~uploadexcel.
    METHODS convert_date
      IMPORTING iv_date        TYPE zaadhar_no
      RETURNING VALUE(ev_date) TYPE zvdate.

ENDCLASS.

CLASS lhc_zhims_i_zbm_pharapp IMPLEMENTATION.

  METHOD get_instance_authorizations.
  ENDMETHOD.

  METHOD setvaliddate.
    DATA :mapped_resp   TYPE RESPONSE FOR MAPPED zhims_i_zbm_pharapp, "response parameters
          failed_resp   TYPE RESPONSE FOR FAILED zhims_i_zbm_pharapp,
          reported_resp TYPE RESPONSE FOR REPORTED zhims_i_zbm_pharapp.
    DATA(valid_from) = cl_abap_context_info=>get_system_date( ).

    DATA(valid_to) = xco_cp=>sy->date( )->add( iv_day = 365
                                               )->as( xco_cp_time=>format->abap
                                               )->value.
    READ ENTITIES OF zhims_i_zbm_pharapp IN LOCAL MODE
 ENTITY zhims_i_zbm_pharapp  ALL FIELDS
 WITH CORRESPONDING #( keys )
 RESULT DATA(materials)
 FAILED DATA(read_failed).


    MODIFY ENTITIES OF zhims_i_zbm_pharapp IN LOCAL MODE
   ENTITY zhims_i_zbm_pharapp

 UPDATE
 FIELDS ( fromdt todt  ) WITH
   VALUE #(  FOR material  IN materials (
                 %key     = material-%key
                 %is_draft = material-%is_draft
                 material = material-material
                 fromdt = valid_from
                 todt   = valid_to

              %control = VALUE #(

                 fromdt    = if_abap_behv=>mk-on
                 todt      = if_abap_behv=>mk-on

                ) ) )
   MAPPED mapped_resp
   FAILED failed_resp
   REPORTED  reported_resp.
  ENDMETHOD.

  METHOD uploadexcel.
    DATA : reported_patient LIKE LINE OF reported-zhims_i_zbm_pharapp.
    TYPES: BEGIN OF ty_phar_approv,
             material  TYPE c LENGTH 18,
             payercat  TYPE zpayer_cat,
             payer     TYPE zadm_id,
             location  TYPE zlocation, "Added on 03.11.2025 for Siliguri Rollout
             payername TYPE c LENGTH 120,
             rate      TYPE zrate,
             approved  TYPE c LENGTH 3,
             fromdt    TYPE c LENGTH 12,
             todt      TYPE c LENGTH 12,
*             zcreatedby       TYPE c LENGTH 50,
*             zcreatedat      TYPE c LENGTH 50,
*             zchngdby        TYPE c LENGTH 50,
*             zlastchanged    TYPE c LENGTH 50,
           END OF ty_phar_approv.

    DATA lt_phar_approv_excel TYPE TABLE FOR CREATE zhims_i_zbm_pharapp.

    DATA ls_phar_approv_excel LIKE LINE OF lt_phar_approv_excel.

    DATA: lt_phar_approv TYPE TABLE OF ty_phar_approv.



    READ TABLE keys ASSIGNING FIELD-SYMBOL(<ls_keys>) INDEX 1.
    IF sy-subrc = 0.
      DATA(lv_filecontent) = <ls_keys>-%param-filecontent.
*      DATA(lv_process) = <ls_keys>-%param-process.
      " LV_FILECONTENT must be populated  with the  complete file content of the .XLSX file
      DATA(lo_read_access) = xco_cp_xlsx=>document->for_file_content( lv_filecontent )->read_access( ).

      " Read Access for the worksheet at position 1 i.e the first  worksheet in the workbook.

*      DATA(lo_worksheet) = lo_read_access->get_workbook( )->worksheet->at_position( 1 ).
      DATA(lo_lt_phar_approv_ws) = lo_read_access->get_workbook( )->worksheet->for_name( 'PHARMACY APPROVAL' ).

      DATA(lo_selection_pattern) =  xco_cp_xlsx_selection=>pattern_builder->simple_from_to(
                                    )->from_column( xco_cp_xlsx=>coordinate->for_alphabetic_value( 'A' )
                                    )->to_column( xco_cp_xlsx=>coordinate->for_alphabetic_value( 'AZ' )
                                    )->from_row( xco_cp_xlsx=>coordinate->for_numeric_value( 2 )
                                    )->get_pattern(  ).

      lo_lt_phar_approv_ws->select( lo_selection_pattern )->row_stream( )->operation->write_to( REF #( lt_phar_approv ) )->if_xco_xlsx_ra_operation~execute( ).
      DELETE ADJACENT DUPLICATES FROM lt_phar_approv.
      LOOP AT lt_phar_approv ASSIGNING FIELD-SYMBOL(<fs_phar_approv>).
        DATA(fromdate) = convert_date( <fs_phar_approv>-fromdt ).
        DATA(todate) = convert_date( <fs_phar_approv>-todt ).
        DATA(lv_matnr) = |{ <fs_phar_approv>-material ALPHA = IN }|.
        DATA(lv_location) = to_upper( <fs_phar_approv>-location ). "Added on 03.11.2025 for Siliguri Rollout

        ls_phar_approv_excel-%cid = lv_matnr && <fs_phar_approv>-payercat && <fs_phar_approv>-payer && <fs_phar_approv>-location.
        ls_phar_approv_excel-%key-material =  lv_matnr .
        ls_phar_approv_excel-%key-payercat = <fs_phar_approv>-payercat .
        ls_phar_approv_excel-%key-payer = <fs_phar_approv>-payer.
        ls_phar_approv_excel-%key-Location = lv_location. "Added on 03.11.2025 for Siliguri Rollout
        ls_phar_approv_excel-payername = <fs_phar_approv>-payername.
        ls_phar_approv_excel-rate     = <fs_phar_approv>-rate.
        ls_phar_approv_excel-approved = <fs_phar_approv>-approved.
        ls_phar_approv_excel-fromdt   = <fs_phar_approv>-fromdt.
        ls_phar_approv_excel-todt     = <fs_phar_approv>-todt.

        APPEND ls_phar_approv_excel TO lt_phar_approv_excel.
        CLEAR: ls_phar_approv_excel.
      ENDLOOP.

      MODIFY ENTITIES OF zhims_i_zbm_pharapp IN LOCAL MODE
      ENTITY zhims_i_zbm_pharapp
      CREATE FIELDS (  material
                       payercat
                       payer
                       Location
                       payername
                       rate
                       approved
                       fromdt
                       todt      ) WITH lt_phar_approv_excel

      MAPPED DATA(lt_mapped_mu)
      FAILED DATA(lt_failed_mu)
      REPORTED DATA(lt_reported_mu).
      IF lt_mapped_mu IS INITIAL AND lt_failed_mu IS INITIAL AND lt_reported_mu IS INITIAL.
        reported_patient-%msg = new_message_with_text(
                      severity = if_abap_behv_message=>severity-information
                      text     = |Uploaded Successful!!!!!!!!!!!!| ).
        APPEND reported_patient  TO reported-zhims_i_zbm_pharapp.
        CLEAR: reported_patient.
      ENDIF.
      CLEAR: lt_phar_approv_excel.

    ENDIF.
  ENDMETHOD.
  METHOD convert_date.
    IF strlen( iv_date ) = 10.
      DATA: new_date TYPE c LENGTH 8,
            day(2),
            month(2),
            year(4).

      day(2) = iv_date(2).
      month(2) = iv_date+3(2).
      year(4) = iv_date+6(4).
      new_date = |{ year }| &&  |{ month }| && |{ day }|.
      ev_date = CONV #( new_date ).
    ELSE.
      DATA(lv_message) =  |Formatting error in Excel Date(DD.MM.YYYY).|.
    ENDIF.
  ENDMETHOD.

ENDCLASS.
