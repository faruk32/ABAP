CLASS lhc_zhims_i_doc_acco_opd DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.

    METHODS get_global_authorizations FOR GLOBAL AUTHORIZATION
   IMPORTING REQUEST requested_authorizations FOR zhims_i_doc_acco_opd RESULT result.

    METHODS setpredefined FOR DETERMINE ON MODIFY
      IMPORTING keys FOR zhims_i_doc_acco_opd~setpredefined.
    METHODS uploadexcel FOR MODIFY
      IMPORTING keys FOR ACTION zhims_i_doc_acco_opd~uploadexcel.

ENDCLASS.

CLASS lhc_zhims_i_doc_acco_opd IMPLEMENTATION.

  METHOD get_global_authorizations.
  ENDMETHOD.
  METHOD setpredefined.
    READ ENTITIES OF zhims_i_doc_acco_opd IN LOCAL MODE
    ENTITY zhims_i_doc_acco_opd ALL FIELDS WITH CORRESPONDING #( keys )
    RESULT DATA(it_doc_opd).
    LOOP AT it_doc_opd INTO DATA(wa_doc_opd).
      DATA doctorid TYPE lifnr.
      doctorid = |{ wa_doc_opd-doctorid ALPHA = IN }|.
      SELECT SINGLE upper( doctorname ) FROM zvh_ext_hos_doc WHERE doctorid = @doctorid
      INTO @DATA(ls_doctorname).
      MODIFY ENTITIES OF zhims_i_doc_acco_opd IN LOCAL MODE
      ENTITY zhims_i_doc_acco_opd UPDATE FIELDS ( docname )
      WITH VALUE #( ( %key = wa_doc_opd-%key
                      %is_draft = wa_doc_opd-%is_draft
                      docname = ls_doctorname
                      %control-docname = if_abap_behv=>mk-on    ) ).
      CLEAR : doctorid.
    ENDLOOP.


  ENDMETHOD.

  METHOD uploadexcel.

    DATA: lt_create_data TYPE TABLE FOR CREATE zhims_i_doc_acco_opd,
          ls_create_data LIKE LINE OF lt_create_data.

    " Variables to hold Excel cell values
    TYPES: BEGIN OF ty_opd,
             doctorid         TYPE zdoctoruid,
             docname          TYPE zdoctorname,
             payercat         TYPE zpayer_cat,
             payerid          TYPE zadm_id,
             payer            TYPE zpackage_details,
             role             TYPE zrplay,
             typecase         TYPE zadm_status,
             radiation_fix    TYPE zamount,
             chemo            TYPE zamount,
             pet_chrg_pat     TYPE zamount,
             bladdercl        TYPE zamount,
             referal_fix_rate TYPE zamount,
             pshysiotherapy   TYPE zamount,
             general_per      TYPE zdocpercentage,
             cardiology       TYPE zdocpercentage,
             hematologist     TYPE zdocpercentage,
             padeatrict       TYPE zdocpercentage,
             radiation        TYPE zdocpercentage,
             brachy           TYPE zdocpercentage,
             reference        TYPE zdocpercentage,
           END OF ty_opd.

    DATA: lt_opd_str TYPE TABLE OF ty_opd.

    READ TABLE keys ASSIGNING FIELD-SYMBOL(<ls_keys>) INDEX 1.
    IF sy-subrc = 0.
      DATA(lv_filecontent) = <ls_keys>-%param-filecontent.
      DATA(lo_read_access) = xco_cp_xlsx=>document->for_file_content( lv_filecontent )->read_access( ).

      DATA(lo_lt_opd_str_ws) = lo_read_access->get_workbook( )->worksheet->for_name( 'OPD' ).

      DATA(lo_selection_pattern) =  xco_cp_xlsx_selection=>pattern_builder->simple_from_to(
                                    )->from_column( xco_cp_xlsx=>coordinate->for_alphabetic_value( 'A' )
                                    )->to_column( xco_cp_xlsx=>coordinate->for_alphabetic_value( 'AZ' )
                                    )->from_row( xco_cp_xlsx=>coordinate->for_numeric_value( 2 )
                                    )->get_pattern(  ).

      lo_lt_opd_str_ws->select( lo_selection_pattern )->row_stream( )->operation->write_to( REF #( lt_opd_str ) )->if_xco_xlsx_ra_operation~execute( ).
      DELETE ADJACENT DUPLICATES FROM lt_opd_str.

      LOOP AT lt_opd_str ASSIGNING FIELD-SYMBOL(<fs_opd_str>).
        TRY.
            DATA(userid)   = cl_abap_context_info=>get_user_business_partner_id( ).
          CATCH cx_abap_context_info_error.
            "handle exception
        ENDTRY.
        TRY.
            DATA(time_zone) = cl_abap_context_info=>get_user_time_zone( ).
          CATCH cx_abap_context_info_error.
            "handle exception
        ENDTRY.
        GET TIME STAMP FIELD DATA(systime).
        CONVERT TIME STAMP systime TIME ZONE time_zone INTO TIME DATA(systime_local).
        CONVERT TIME STAMP systime TIME ZONE time_zone INTO DATE DATA(systime_date).
        TRY.
            DATA(lv_uuid) = cl_system_uuid=>create_uuid_x16_static( ).
          CATCH cx_uuid_error.
            "handle exception
        ENDTRY.
        ls_create_data = VALUE #(
            %cid             = lv_uuid && <fs_opd_str>-doctorid && <fs_opd_str>-payercat && <fs_opd_str>-payerid
            %key-zuid        = lv_uuid " Temporary Key for EML
            %key-doctorid    = <fs_opd_str>-doctorid
            %key-payercat    = <fs_opd_str>-payercat
            %key-payerid     = <fs_opd_str>-payerid
            docname          = to_upper( <fs_opd_str>-docname )
            payer            = to_upper( <fs_opd_str>-payer )
            role             = to_upper( <fs_opd_str>-role )
            typecase         = to_upper( <fs_opd_str>-typecase )
            radiation_fix    = <fs_opd_str>-radiation_fix
            chemo            = <fs_opd_str>-chemo
            pet_chrg_pat     = <fs_opd_str>-pet_chrg_pat
            bladdercl        = <fs_opd_str>-bladdercl
            referal_fix_rate = <fs_opd_str>-referal_fix_rate
            pshysiotherapy   = <fs_opd_str>-pshysiotherapy
            cuky_field       = 'INR'
            general_per      = <fs_opd_str>-general_per
            cardiology       = <fs_opd_str>-cardiology
            hematologist     = <fs_opd_str>-hematologist
            padeatrict       = <fs_opd_str>-padeatrict
            radiation        = <fs_opd_str>-radiation
            brachy           = <fs_opd_str>-brachy
            reference        = <fs_opd_str>-reference
            zcreatedby        = userid
            zcreatedat        = systime
            zchangedby        = userid
            zlcllastchanged   = systime
            zlastchanged      = systime
            ).

        APPEND ls_create_data TO lt_create_data.
        CLEAR : ls_create_data, lv_uuid, time_zone, systime_local, systime_date, userid.
      ENDLOOP.
      " 5. Modify Entity (Save to DB via EML)
      IF lt_create_data IS NOT INITIAL.
        MODIFY ENTITIES OF zhims_i_doc_acco_opd IN LOCAL MODE
          ENTITY zhims_i_doc_acco_opd
          CREATE FIELDS ( zuid doctorid payercat payerid payer docname
                          role typecase general_per cardiology hematologist
                          padeatrict radiation radiation_fix brachy cuky_field
                          chemo pet_chrg_pat bladdercl reference referal_fix_rate
                          pshysiotherapy zcreatedby zcreatedat zchangedby
                          zlcllastchanged zlastchanged ) WITH  lt_create_data
          MAPPED DATA(ls_mapped)
          FAILED DATA(ls_failed)
          REPORTED DATA(ls_reported).
      ENDIF.


      IF ls_failed IS INITIAL.
        APPEND VALUE #( %key = ls_create_data-%key
                        %msg = new_message_with_text( severity = if_abap_behv_message=>severity-success
                                                      text = 'Excel Data Uploaded Successfully' )
                      ) TO reported-zhims_i_doc_acco_opd.
      ELSE.
        LOOP AT ls_reported-zhims_i_doc_acco_opd INTO DATA(ls_rep).
          APPEND ls_rep TO reported-zhims_i_doc_acco_opd.
          APPEND VALUE #( %tky = ls_rep-%tky
                          %msg = new_message_with_text( severity = if_abap_behv_message=>severity-error
                                                  text = |{ ls_rep-%cid }Error parsing Excel file.| )
                  ) TO reported-zhims_i_doc_acco_opd.
        ENDLOOP.
      ENDIF.
    ENDIF.






  ENDMETHOD.

ENDCLASS.
