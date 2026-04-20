CLASS lhc_zhims_i_nephro_med DEFINITION INHERITING FROM cl_abap_behavior_handler.

  PRIVATE SECTION.

    METHODS mandatory_field_check FOR VALIDATE ON SAVE
      IMPORTING keys FOR zhims_i_nephro_med~mandatory_field_check.

ENDCLASS.

CLASS lhc_zhims_i_nephro_med IMPLEMENTATION.

  METHOD mandatory_field_check.
    DATA permission_request TYPE STRUCTURE FOR PERMISSIONS REQUEST zhims_i_nephro_med.
    DATA reported_patient LIKE LINE OF reported-zhims_i_nephro_med.
    DATA(description_permission_request) = CAST cl_abap_structdescr( cl_abap_typedescr=>describe_by_data_ref( REF #( permission_request-%field ) ) ).
    DATA(components_permission_request) = description_permission_request->get_components(  ).

    LOOP AT components_permission_request INTO DATA(component_permission_request).
      permission_request-%field-(component_permission_request-name) = if_abap_behv=>mk-on.
    ENDLOOP.

    " Get current field values
    READ ENTITIES OF zhims_i_presc_nephro IN LOCAL MODE
    ENTITY zhims_i_nephro_med
      ALL FIELDS
      WITH CORRESPONDING #( keys )
      RESULT DATA(entities).

    LOOP AT entities INTO DATA(entity).

      GET PERMISSIONS ONLY INSTANCE FEATURES ENTITY zhims_i_nephro_med
                FROM VALUE #( ( %key = entity-%key  ) )
                REQUEST permission_request
                RESULT DATA(permission_result)
                FAILED DATA(failed_permission_result)
                REPORTED DATA(reported_permission_result).

      LOOP AT components_permission_request INTO component_permission_request.

        "permission result for instances (field ( features : instance ) MandFieldInstfeat;) is stored in an internal table.
        "So we have to retrieve the information for the current entity
        "whereas the global information (field ( mandatory ) MandFieldBdef;) is stored in a structure

        IF ( permission_result-instances[ KEY entity opdbill = entity-opdbill zuid = entity-zuid   ]-%field-(component_permission_request-name) = if_abap_behv=>fc-f-mandatory OR
             permission_result-global-%field-(component_permission_request-name) = if_abap_behv=>fc-f-mandatory ) AND
             entity-(component_permission_request-name) IS INITIAL.

          APPEND VALUE #( %tky = entity-%tky ) TO failed-zhims_i_nephro_med.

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

          APPEND reported_patient  TO reported-zhims_i_nephro_med.

        ENDIF.
      ENDLOOP.

    ENDLOOP.
  ENDMETHOD.

ENDCLASS.

CLASS lhc_zhimsiprescnephro DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.

    METHODS get_global_authorizations FOR GLOBAL AUTHORIZATION
      IMPORTING REQUEST requested_authorizations FOR zhimsiprescnephro RESULT result.
    METHODS setpredefined_data FOR DETERMINE ON MODIFY
      IMPORTING keys FOR zhimsiprescnephro~setpredefined_data.
    METHODS system_datetime FOR DETERMINE ON SAVE
      IMPORTING keys FOR zhimsiprescnephro~system_datetime.
    METHODS get_instance_features FOR INSTANCE FEATURES
      IMPORTING keys REQUEST requested_features FOR zhimsiprescnephro RESULT result.

*    METHODS Print FOR MODIFY
*      IMPORTING keys FOR ACTION ZhimsIPrescNephro~Print.
    METHODS print FOR MODIFY
      IMPORTING keys FOR ACTION zhimsiprescnephro~print RESULT result.
    METHODS fetchdata FOR DETERMINE ON MODIFY
      IMPORTING keys FOR zhimsiprescnephro~fetchdata.
    METHODS mandatory_field_check FOR VALIDATE ON SAVE
      IMPORTING keys FOR zhimsiprescnephro~mandatory_field_check.
    METHODS earlynumbering_cba_child FOR NUMBERING
      IMPORTING entities FOR CREATE zhimsiprescnephro\_child.
    METHODS:  __json2abap
      IMPORTING
        ir_input_data TYPE data
      CHANGING
        cr_abap_data  TYPE data.

ENDCLASS.

CLASS lhc_zhimsiprescnephro IMPLEMENTATION.

  METHOD get_global_authorizations.
    TRY.
        DATA(lv_user_bp) = cl_abap_context_info=>get_user_business_partner_id( ).
      CATCH cx_abap_context_info_error.
        ""handle exception
    ENDTRY.
    SELECT SINGLE * FROM zauth_admin_tab
    WHERE appname = 'NEPHRO'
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

    IF requested_authorizations-%action-print = if_abap_behv=>mk-on.
      IF ls_auth-readflag = abap_true.
        result-%action-print =  if_abap_behv=>auth-allowed.
      ELSE.
        result-%action-print =  if_abap_behv=>auth-unauthorized .
      ENDIF.
    ENDIF.
  ENDMETHOD.

  METHOD setpredefined_data.
    READ ENTITIES OF zhims_i_presc_nephro IN LOCAL MODE
     ENTITY zhimsiprescnephro ALL FIELDS WITH
     CORRESPONDING #( keys ) RESULT DATA(it_nursing).
    LOOP AT it_nursing INTO DATA(wa_nurse).

      SELECT SINGLE * FROM zvh_opd_bill WHERE opdbill = @wa_nurse-opdbill INTO @DATA(ls_pat_detl).
      SELECT SINGLE * FROM zopd_nurse_presc WHERE opdbill = @wa_nurse-opdbill INTO @DATA(ls_nur_detl).

      MODIFY ENTITIES OF zhims_i_presc_nephro IN LOCAL MODE
      ENTITY zhimsiprescnephro
      UPDATE FIELDS ( patientname gender patientid opddate doctorname doctorid age ageunit
                      payername phybp phyresp phyheight phyweight physpo2 phyhr  )
      WITH VALUE #( ( %key = wa_nurse-%key
                      %is_draft = wa_nurse-%is_draft
                      patientname       = ls_pat_detl-patientname
                      gender            = ls_pat_detl-gender
                      patientid         = ls_pat_detl-patientid
                      opddate           = ls_pat_detl-opddate
                      doctorname        = ls_pat_detl-doctorname
                      doctorid          = ls_pat_detl-doctorid
                      age               = ls_pat_detl-age
                      ageunit           = ls_pat_detl-age_unit
                      payername         = ls_pat_detl-payername
                      phybp             =  ls_nur_detl-bodypres
*                      phytemp         =  ls_nur_detl-bodytemp
                      phyresp           =  ls_nur_detl-resprate
                      phyheight         =  ls_nur_detl-height
                      phyweight         =  ls_nur_detl-weight
                      physpo2           =  ls_nur_detl-spo2
                      phyhr             =  ls_nur_detl-pulse
*                      phy_pulse        =  ls_nur_detl-pulse
*                      phy_rhythm       =  ls_nur_detl-resprate
                  %control  = VALUE #(
                      patientname       = if_abap_behv=>mk-on
                      gender            = if_abap_behv=>mk-on
                      patientid         = if_abap_behv=>mk-on
                      opddate           = if_abap_behv=>mk-on
                      doctorname        = if_abap_behv=>mk-on
                      doctorid          = if_abap_behv=>mk-on
                      age               = if_abap_behv=>mk-on
                      ageunit           = if_abap_behv=>mk-on
                      payername         = if_abap_behv=>mk-on
                      phybp             = if_abap_behv=>mk-on
*                      phytemp         = if_abap_behv=>mk-on
                      phyresp           = if_abap_behv=>mk-on
                      phyheight         = if_abap_behv=>mk-on
                      phyweight         = if_abap_behv=>mk-on
                      physpo2           = if_abap_behv=>mk-on
                      phyhr             = if_abap_behv=>mk-on
*                      phypulse        = if_abap_behv=>m7

                       ) ) ).
    ENDLOOP.
  ENDMETHOD.

  METHOD system_datetime.
    TRY.
        DATA(time_zone) = cl_abap_context_info=>get_user_time_zone( ).
      CATCH cx_abap_context_info_error.

    ENDTRY.
    GET TIME STAMP FIELD DATA(systime).

    CONVERT TIME STAMP systime TIME ZONE time_zone INTO TIME DATA(systime_local).
    CONVERT TIME STAMP systime TIME ZONE time_zone INTO DATE DATA(sys_date).
    READ ENTITIES OF zhims_i_presc_nephro IN LOCAL MODE
      ENTITY zhimsiprescnephro ALL FIELDS WITH
      CORRESPONDING #( keys ) RESULT DATA(it_nursing).
    MODIFY ENTITIES OF zhims_i_presc_nephro IN LOCAL MODE
      ENTITY zhimsiprescnephro
      UPDATE FIELDS ( zdate ztime )
      WITH VALUE #( FOR ls_nurs IN it_nursing (
                                                %key = ls_nurs-%key
                                                %is_draft = ls_nurs-%is_draft
                                                zdate = sys_date
                                                ztime =  systime_local
                                                %control = VALUE #(
                                                zdate = if_abap_behv=>mk-on
                                                ztime =  if_abap_behv=>mk-on
                                                 ) ) ).
  ENDMETHOD.

  METHOD get_instance_features.
    TRY.
        DATA(lv_user_bp) = cl_abap_context_info=>get_user_business_partner_id( ).
      CATCH cx_abap_context_info_error.
        "handle exception
    ENDTRY.

    SELECT SINGLE * FROM zauth_admin_tab
    WHERE appname = 'NEPHRO'
    AND userid = @lv_user_bp
    INTO @DATA(ls_auth_seritem).

    READ ENTITIES OF zhims_i_presc_nephro IN LOCAL MODE
    ENTITY zhimsiprescnephro ALL FIELDS WITH
    CORRESPONDING #( keys ) RESULT DATA(lt_nephro).
    LOOP AT  lt_nephro INTO DATA(ls_nephro).

      APPEND VALUE #(
    %tky = ls_nephro-%tky



   %action-edit  = COND #( WHEN ls_auth_seritem-updateflag IS NOT INITIAL
                                   THEN if_abap_behv=>fc-o-enabled
                                   ELSE if_abap_behv=>fc-o-disabled )
    %action-print  = COND #( WHEN ls_nephro-%is_draft = if_abap_behv=>mk-off AND ls_auth_seritem-readflag IS NOT INITIAL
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

  METHOD print.
    TYPES : BEGIN OF st_row2,
              scrotmy TYPE  string,
              scrotmn TYPE string,
            END OF st_row2,
            BEGIN OF st_row3,
              penisy TYPE string,
              penisn TYPE string,
            END OF st_row3,
            BEGIN OF st_row4,
              prosty TYPE string,
              prostn TYPE string,
            END OF st_row4,
            BEGIN OF st_row6,
              mgeabn TYPE string,
            END OF st_row6,

            BEGIN OF st_row8,
              breasty TYPE string,
              breastn TYPE string,
            END OF st_row8,
            BEGIN OF st_row9,
              shapey TYPE string,
              shapen TYPE string,
            END OF st_row9,
            BEGIN OF st_row11,
              chestabn TYPE string,
            END OF st_row11.

    TYPES: BEGIN OF st_rrow2,
             exgeny TYPE string,
             exgenn TYPE string,
           END OF st_rrow2.
    TYPES: BEGIN OF st_rrow3,
             dischrgy TYPE string,
             dischrgn TYPE string,
           END OF st_rrow3.
    TYPES: BEGIN OF st_rrow4,
             cervixy TYPE string,
             cervixn TYPE string,
           END OF st_rrow4.
    TYPES: BEGIN OF st_rrow5,
             uterusy TYPE string,
             uterusn TYPE string,
           END OF st_rrow5.
    TYPES: BEGIN OF st_rrow6,
             adnexay TYPE string,
             adnexan TYPE string,
           END OF st_rrow6.
    TYPES: BEGIN OF st_rrow8,
             fgeabn TYPE string,
           END OF st_rrow8.

    TYPES: BEGIN OF st_med_row,
             medi_name TYPE string,
             route     TYPE string,
             dosage    TYPE string,
             value     TYPE string,
             duration  TYPE string,
             when      TYPE string,
           END OF st_med_row.
    TYPES : BEGIN OF ty_note,
              notetxt   TYPE c LENGTH 20,
              notevalue TYPE c LENGTH 1000,
            END OF ty_note.
    DATA : lt_med_row TYPE TABLE OF st_med_row,
           wa_med_row TYPE st_med_row.
    DATA: wa_note TYPE ty_note,
          it_note TYPE TABLE OF ty_note.
    TYPES: BEGIN OF st_xml,
             opdbill       TYPE zpresc_nephro-opd_bill,
             uhid          TYPE  zpresc_nephro-patientid,
             patname       TYPE string,
             docname       TYPE zpresc_nephro-doctorname,
             billdate      TYPE zpresc_nephro-opddate,
             patage        TYPE string,
             gender        TYPE zpresc_nephro-gender,
             vistdate      TYPE zpresc_nephro-zdate,
             payername     TYPE zpresc_nephro-payername,
             chiefvalue    TYPE string,
             present_his   TYPE string,
             allergy       TYPE string,
             nopain        TYPE string,
             pain          TYPE string,
*             mgeabn        TYPE string,
*             chestabn      TYPE string,
*             fgeabn        TYPE string,
             pain_m_n      TYPE string,
             pain_m_y      TYPE string,
             pain_scoretxt TYPE string,
             pain_score    TYPE string,
             past_medi     TYPE string,
             family_hist   TYPE string,
             social_hist   TYPE string,
             current_medi  TYPE string,
             hr            TYPE string,
             bp            TYPE string,
             rr            TYPE string,
             spo2          TYPE string,
             height        TYPE string,
             weight        TYPE string,
             phynote       TYPE string,
             nutrition     TYPE string,
             prognosis     TYPE string,
             appearance    TYPE string,


             row2          TYPE STANDARD TABLE OF st_row2 WITH EMPTY KEY,
             row3          TYPE STANDARD TABLE OF st_row3 WITH EMPTY KEY,
             row4          TYPE STANDARD TABLE OF st_row4 WITH EMPTY KEY,
             row6          TYPE STANDARD TABLE OF st_row6 WITH EMPTY KEY,
             row8          TYPE STANDARD TABLE OF st_row8 WITH EMPTY KEY,
             row9          TYPE STANDARD TABLE OF st_row9 WITH EMPTY KEY,
             row11         TYPE STANDARD TABLE OF st_row11 WITH EMPTY KEY,

             rrow2         TYPE STANDARD TABLE OF st_rrow2 WITH EMPTY KEY,
             rrow3         TYPE STANDARD TABLE OF st_rrow3 WITH EMPTY KEY,
             rrow4         TYPE STANDARD TABLE OF st_rrow4 WITH EMPTY KEY,
             rrow5         TYPE STANDARD TABLE OF st_rrow5 WITH EMPTY KEY,
             rrow6         TYPE STANDARD TABLE OF st_rrow6 WITH EMPTY KEY,
             rrow8         TYPE STANDARD TABLE OF st_rrow8 WITH EMPTY KEY,

             prodiago      TYPE string,
             inv_plan      TYPE string,
             main_treat    TYPE string,
             med_row       TYPE STANDARD TABLE OF st_med_row WITH EMPTY KEY,
             note          TYPE STANDARD TABLE OF ty_note WITH NON-UNIQUE DEFAULT KEY,
             elos          TYPE string,
             remarks       TYPE string,
             ifoth         TYPE string,
             followdate    TYPE string,
             docname_f     TYPE string,
             degree        TYPE string,
             reg_no        TYPE string,
             hr_yes        TYPE string,
             hr_no         TYPE string,
             curr_date     TYPE sydate,
             curr_time     TYPE syuzeit,
             signature     TYPE xstring,
           END OF st_xml.
    DATA : lt_xml TYPE STANDARD TABLE OF st_xml,
           wa_xml TYPE st_xml.

    DATA:lt_row2  TYPE STANDARD TABLE OF st_row2,
         wa_row2  TYPE st_row2,
         lt_row3  TYPE STANDARD TABLE OF st_row3,
         wa_row3  TYPE st_row3,
         lt_row4  TYPE STANDARD TABLE OF  st_row4,
         wa_row4  TYPE st_row4,
         lt_row6  TYPE STANDARD TABLE OF  st_row6,
         wa_row6  TYPE st_row6,
         lt_row8  TYPE STANDARD TABLE OF  st_row8,
         wa_row8  TYPE st_row8,
         lt_row9  TYPE STANDARD TABLE OF  st_row9,
         wa_row9  TYPE st_row9,
         lt_row11 TYPE STANDARD TABLE OF  st_row11,
         wa_row11 TYPE st_row11.

    DATA:lt_rrow2 TYPE STANDARD TABLE OF st_rrow2,
         wa_rrow2 TYPE st_rrow2,
         lt_rrow3 TYPE STANDARD TABLE OF st_rrow3,
         wa_rrow3 TYPE st_rrow3,
         lt_rrow4 TYPE STANDARD TABLE OF  st_rrow4,
         wa_rrow4 TYPE st_rrow4,
         lt_rrow5 TYPE STANDARD TABLE OF  st_rrow5,
         wa_rrow5 TYPE st_rrow5,
         lt_rrow6 TYPE STANDARD TABLE OF  st_rrow6,
         wa_rrow6 TYPE st_rrow6,
         lt_rrow8 TYPE STANDARD TABLE OF  st_rrow8,
         wa_rrow8 TYPE st_rrow8.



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

    DATA: rs_form TYPE ty_form_body.
    DATA: rs_form_rcpt TYPE ty_form_body.
    DATA: rs_template TYPE ty_template_body.
    DATA: rs_template_rcpt TYPE ty_template_body.
    DATA: lv_cdate TYPE datum .

    DATA: ls_cookies TYPE if_web_http_request=>cookies .
    DATA: base64encoder TYPE REF TO cl_web_http_utility.
    DATA(demo_mode) = abap_false.

    DATA http_header_fields  TYPE if_web_http_request=>name_value_pairs  .
    DATA tpuser TYPE string.
    DATA tppassword TYPE string.
    DATA temp_keys LIKE keys.

    DATA: e_months TYPE i,
          e_days   TYPE i,
          e_years  TYPE i,
          e_year   TYPE string,
          e_month  TYPE string,
          e_day    TYPE string.

    TRY.
        DATA(time_zone) = cl_abap_context_info=>get_user_time_zone( ).
      CATCH cx_abap_context_info_error.
        "handle exception
    ENDTRY.
    GET TIME STAMP FIELD DATA(systime).
    CONVERT TIME STAMP systime TIME ZONE time_zone INTO TIME DATA(systime_local).
    CONVERT TIME STAMP systime TIME ZONE time_zone INTO DATE DATA(sys_date).

    READ ENTITIES OF zhims_i_presc_nephro IN LOCAL MODE
    ENTITY zhimsiprescnephro
    ALL FIELDS
    WITH CORRESPONDING #(  keys )
    RESULT DATA(it_presc_nephro).

    READ ENTITIES OF zhims_i_presc_nephro IN LOCAL MODE
    ENTITY zhimsiprescnephro BY \_child
    ALL FIELDS
    WITH CORRESPONDING #( it_presc_nephro )
    RESULT DATA(it_nephro_med).

    LOOP AT it_presc_nephro ASSIGNING FIELD-SYMBOL(<fs_presc_nephro_pdf>).
      SELECT SINGLE * FROM zhims_i_zopd_nursing_station WHERE opdbill = @<fs_presc_nephro_pdf>-opdbill INTO @DATA(ls_nurs_detl).
      SELECT SINGLE * FROM zopd_bill WHERE opd_bill = @<fs_presc_nephro_pdf>-opdbill INTO @DATA(ls_payer).
      SELECT SINGLE * FROM zclinic_book WHERE opd_id = @<fs_presc_nephro_pdf>-opdbill AND doctorid = @<fs_presc_nephro_pdf>-doctorid INTO @DATA(ls_clinic).
      SELECT SINGLE * FROM zpatient_reg
      WHERE customerid EQ @<fs_presc_nephro_pdf>-patientid
      INTO  @DATA(ls_patreg).

      DATA(obj_class) = NEW zdate_to_age(  ).
      lv_cdate = sys_date.
      obj_class->date_to_age( EXPORTING i_from_date = ls_patreg-zdob i_to_date = lv_cdate IMPORTING e_age_years = e_years e_age_months = e_months e_age_days = e_days ).
      e_year = e_years.
      e_month = e_months.
      e_day = e_days.
      SHIFT ls_patreg-zage LEFT DELETING LEADING '0'.
      IF ls_patreg-zdob IS NOT INITIAL.
        IF e_year IS NOT INITIAL AND e_month IS NOT INITIAL AND e_day IS NOT INITIAL.
          CONCATENATE e_year 'Year(s)' e_month 'Month(s)' e_day 'Day(s)' INTO wa_xml-patage SEPARATED BY space.
        ELSEIF e_year IS INITIAL AND e_month IS NOT INITIAL AND e_day IS NOT INITIAL.
          CONCATENATE  e_month 'Month(s)' e_day 'Day(s)' INTO wa_xml-patage SEPARATED BY space.
        ELSEIF e_year IS INITIAL AND e_month IS INITIAL AND e_day IS NOT INITIAL .
          CONCATENATE e_day 'Day(s)' INTO wa_xml-patage SEPARATED BY space.
        ENDIF.
      ELSE.
        CONCATENATE ls_patreg-zage ls_patreg-zage_unit INTO wa_xml-patage SEPARATED BY space.
      ENDIF.
      CONCATENATE ls_patreg-ztitle ls_patreg-zfname ls_patreg-zmname ls_patreg-zlname INTO wa_xml-patname SEPARATED BY space.
      wa_xml-opdbill        = <fs_presc_nephro_pdf>-opdbill.
*      wa_xml-patname        = ls_payer-pat_name.
      wa_xml-docname        = ls_clinic-docname.
      wa_xml-billdate       = ls_payer-zdate.
      wa_xml-uhid           = <fs_presc_nephro_pdf>-patientid.
      wa_xml-gender         = ls_patreg-zgender.
      wa_xml-vistdate       = ls_clinic-book_date.
      wa_xml-payername      = ls_payer-payername.
      wa_xml-chiefvalue     =  <fs_presc_nephro_pdf>-chiefcomp.
      wa_xml-present_his    = <fs_presc_nephro_pdf>-histprstill.
      wa_xml-allergy        = <fs_presc_nephro_pdf>-allergy.

      IF <fs_presc_nephro_pdf>-painscrn = 'YES'.
        wa_xml-nopain        = '0'.
        wa_xml-pain          = '1'.
        wa_xml-pain_scoretxt = 'Pain Score:'.
        wa_xml-pain_score    = <fs_presc_nephro_pdf>-painscore.
      ENDIF.
*      wa_xml-nopain
*      wa_xml-pain
*      wa_xml-mgeabn = <fs_presc_nephro_pdf>-MgeAbn.
*      wa_xml-chestabn = <fs_presc_nephro_pdf>-ChestAbn.
*      wa_xml-fgeabn = <fs_presc_nephro_pdf>-FgeAbn.
      IF <fs_presc_nephro_pdf>-painmanage = 'YES'.
        wa_xml-pain_m_n      = '0'.
        wa_xml-pain_m_y      = '1'.
      ELSEIF <fs_presc_nephro_pdf>-painmanage = 'NO'.
        wa_xml-pain_m_n      = '1'.
        wa_xml-pain_m_y      = '0'.
      ENDIF.
*      wa_xml-pain_m_n
*      wa_xml-pain_m_y
*      wa_xml-pain_scoretxt
*      wa_xml-pain_score
      wa_xml-past_medi = <fs_presc_nephro_pdf>-pastmedhist.
      wa_xml-family_hist = <fs_presc_nephro_pdf>-familyhist.
      wa_xml-social_hist = <fs_presc_nephro_pdf>-socialhist.
      wa_xml-current_medi = <fs_presc_nephro_pdf>-currmedi.
      wa_xml-hr = <fs_presc_nephro_pdf>-phyhr.
      wa_xml-bp = <fs_presc_nephro_pdf>-phybp.
      wa_xml-rr = <fs_presc_nephro_pdf>-phyresp.
      wa_xml-spo2 = <fs_presc_nephro_pdf>-physpo2.
      wa_xml-height = <fs_presc_nephro_pdf>-phyheight.
      wa_xml-weight = <fs_presc_nephro_pdf>-phyweight.
      wa_xml-appearance = <fs_presc_nephro_pdf>-appearance.
      wa_xml-phynote    = <fs_presc_nephro_pdf>-phynote.
      wa_xml-nutrition  = <fs_presc_nephro_pdf>-nutrition.
      wa_xml-prognosis  = <fs_presc_nephro_pdf>-prognosis.

      IF <fs_presc_nephro_pdf>-mgescrotum = 'YES'.
        wa_row2-scrotmy = 'YES'.
      ELSEIF <fs_presc_nephro_pdf>-mgescrotum = 'NO'.
        wa_row2-scrotmn = 'NO'.
      ENDIF.
      IF <fs_presc_nephro_pdf>-mgepennm = 'YES'.
        wa_row3-penisy = 'YES'.
      ELSEIF <fs_presc_nephro_pdf>-mgepennm = 'NO'.
        wa_row3-penisn = 'NO'.
      ENDIF.
      IF <fs_presc_nephro_pdf>-mgeprostnm = 'YES'.
        wa_row4-prosty = 'YES'.
      ELSEIF <fs_presc_nephro_pdf>-mgeprostnm = 'NO'.
        wa_row4-prostn = 'NO'.
      ENDIF.
      wa_row6-mgeabn = <fs_presc_nephro_pdf>-mgeabn.


*      IF <fs_presc_nephro_pdf>-MgeScrotum = 'YES' OR
*      <fs_presc_nephro_pdf>-MgePenNm = 'YES' OR
*      <fs_presc_nephro_pdf>-MgeProstNm = 'YES'.
**        wa_xml-mgeabn = <fs_presc_nephro_pdf>-MgeAbn.
*      ENDIF.

      IF <fs_presc_nephro_pdf>-chestbrenm = 'YES'.
        wa_row8-breasty = 'YES'.
      ELSEIF <fs_presc_nephro_pdf>-chestbrenm = 'NO'.
        wa_row8-breastn = 'NO'.
      ENDIF.
      IF <fs_presc_nephro_pdf>-chestshapepnm = 'YES'.
        wa_row9-shapey = 'YES'.
      ELSEIF <fs_presc_nephro_pdf>-chestshapepnm = 'NO'.
        wa_row9-shapen = 'NO'.
      ENDIF.

      wa_row11-chestabn = <fs_presc_nephro_pdf>-chestabn.


      APPEND wa_row2  TO  lt_row2.
      APPEND wa_row3  TO  lt_row3.
      APPEND wa_row4  TO  lt_row4.
      APPEND wa_row6  TO  lt_row6.
      APPEND wa_row8  TO  lt_row8.
      APPEND wa_row9  TO  lt_row9.
      APPEND wa_row11  TO  lt_row11.
      MOVE-CORRESPONDING lt_row2    TO wa_xml-row2.
      MOVE-CORRESPONDING lt_row3    TO wa_xml-row3.
      MOVE-CORRESPONDING lt_row4    TO wa_xml-row4.
      MOVE-CORRESPONDING lt_row6    TO wa_xml-row6.
      MOVE-CORRESPONDING lt_row8    TO wa_xml-row8.
      MOVE-CORRESPONDING lt_row9    TO wa_xml-row9.
      MOVE-CORRESPONDING lt_row11    TO wa_xml-row11.

*      RRow2
      IF <fs_presc_nephro_pdf>-fgegentnm = 'YES'.
        wa_rrow2-exgeny = 'YES'.
      ELSEIF <fs_presc_nephro_pdf>-fgegentnm = 'NO'.
        wa_rrow2-exgenn = 'NO'.
      ENDIF.
*    RRow3
      IF <fs_presc_nephro_pdf>-fgedischarge = 'YES'.
        wa_rrow3-dischrgy = 'YES'.
      ELSEIF <fs_presc_nephro_pdf>-fgegentnm = 'NO'.
        wa_rrow3-dischrgn = 'NO'.
      ENDIF.
*      RRow4
      IF <fs_presc_nephro_pdf>-fgecervix = 'YES'.
        wa_rrow4-cervixy = 'YES'.
      ELSEIF <fs_presc_nephro_pdf>-fgecervix = 'NO'.
        wa_rrow4-cervixn = 'NO'.
      ENDIF.
*      RRow5
      IF <fs_presc_nephro_pdf>-fgeuterus = 'YES'.
        wa_rrow5-uterusy = 'YES'.
      ELSEIF <fs_presc_nephro_pdf>-fgeuterus = 'NO'.
        wa_rrow5-uterusn = 'NO'.
      ENDIF.
*      RRow6
      IF <fs_presc_nephro_pdf>-fgeadenexa = 'YES'.
        wa_rrow6-adnexay = 'YES'.
      ELSEIF <fs_presc_nephro_pdf>-fgeadenexa = 'NO'.
        wa_rrow6-adnexan = 'NO'.
      ENDIF.
      wa_rrow8-fgeabn = <fs_presc_nephro_pdf>-fgeabn.
      APPEND wa_rrow2  TO  lt_rrow2.
      APPEND wa_rrow3  TO  lt_rrow3.
      APPEND wa_rrow4  TO  lt_rrow4.
      APPEND wa_rrow5  TO  lt_rrow5.
      APPEND wa_rrow6  TO  lt_rrow6.
      APPEND wa_rrow8  TO  lt_rrow8.
      MOVE-CORRESPONDING lt_rrow2   TO wa_xml-rrow2.
      MOVE-CORRESPONDING lt_rrow3   TO wa_xml-rrow3.
      MOVE-CORRESPONDING lt_rrow4   TO wa_xml-rrow4.
      MOVE-CORRESPONDING lt_rrow5   TO wa_xml-rrow5.
      MOVE-CORRESPONDING lt_rrow6   TO wa_xml-rrow6.
      MOVE-CORRESPONDING lt_rrow8   TO wa_xml-rrow8.

      wa_xml-prodiago =   <fs_presc_nephro_pdf>-pfdiagnosis.
      wa_xml-inv_plan = <fs_presc_nephro_pdf>-treatinves.

      SORT : it_nephro_med BY slno ASCENDING.
      DATA(note_flag) = 1.
      LOOP AT it_nephro_med ASSIGNING FIELD-SYMBOL(<fs_presc_nephro_med>) .
        CONCATENATE <fs_presc_nephro_med>-medcinname '(' <fs_presc_nephro_med>-productstatus ')' INTO wa_med_row-medi_name SEPARATED BY space.

        wa_med_row-route = <fs_presc_nephro_med>-route.
        wa_med_row-value = <fs_presc_nephro_med>-value.
        wa_med_row-dosage = <fs_presc_nephro_med>-dosage.
        wa_med_row-duration = <fs_presc_nephro_med>-duration.
        wa_med_row-when = <fs_presc_nephro_med>-zwhen.
        IF <fs_presc_nephro_med>-note IS NOT INITIAL.
          IF note_flag = 1.
            wa_note-notetxt = 'NOTE :'.
            note_flag += 1.
          ENDIF.
          CONCATENATE <fs_presc_nephro_med>-medcinname ':' <fs_presc_nephro_med>-note INTO wa_note-notevalue SEPARATED BY space.
          APPEND wa_note TO it_note.
          CLEAR:  wa_note.
        ENDIF.
        APPEND wa_med_row  TO  lt_med_row.
      ENDLOOP.
      MOVE-CORRESPONDING lt_med_row    TO wa_xml-med_row.
      MOVE-CORRESPONDING it_note TO wa_xml-note.
      wa_xml-main_treat = <fs_presc_nephro_pdf>-treatmain.
*      wa_xml-elos  =  <fs_presc_nephro_pdf>-HosStay.
      IF <fs_presc_nephro_pdf>-hosrequir = 'YES'.
        wa_xml-hr_yes = '1'.
        wa_xml-hr_no = '0'.
        wa_xml-elos = <fs_presc_nephro_pdf>-hosstay.
      ELSEIF <fs_presc_nephro_pdf>-hosrequir = 'NO'.
        wa_xml-hr_yes = '0'.
        wa_xml-hr_no = '1'.
      ENDIF.
*      wa_xml-hr_yes
*      wa_xml-hr_no

      wa_xml-remarks = <fs_presc_nephro_pdf>-remarks.
      wa_xml-ifoth = <fs_presc_nephro_pdf>-ifothers.
      wa_xml-followdate = <fs_presc_nephro_pdf>-followdate.

*      SELECT SINGLE * FROM zvh_doctors WHERE doctorid = @<fs_presc_nephro_pdf>-Doctorid
*            INTO @DATA(doc_details).

      SELECT SINGLE * FROM zdoctor_sign WHERE doctoruserid = @<fs_presc_nephro_pdf>-zcreatedby INTO @DATA(user_details).
      SELECT SINGLE * FROM zvh_doctors WHERE doctorid = @user_details-doctorid
      INTO @DATA(doc_details).

      wa_xml-docname_f = doc_details-doctorname.
      wa_xml-degree = doc_details-doctordegree.
      wa_xml-reg_no = doc_details-doctorreg.

      wa_xml-curr_date = sys_date.
      wa_xml-curr_time = systime_local.
      SELECT SINGLE attachment FROM zdoctor_sign WHERE doctoruserid = @<fs_presc_nephro_pdf>-zcreatedby INTO @wa_xml-signature.

      DATA(lo_xml_conv2) = cl_sxml_string_writer=>create( type = if_sxml=>co_xt_xml10 ).
      CALL TRANSFORMATION zopd_doc_presc_nephrology SOURCE root = wa_xml  RESULT XML lo_xml_conv2.

      DATA(ls_output_pres) = lo_xml_conv2->get_output(  ).

      TRY.
          "create http destination by url; API endpoint for API sandbox
          DATA(lo_http_destination_pres) =
            cl_http_destination_provider=>create_by_url( 'https://sap-cloud-sp42aw1w.authentication.us10.hana.ondemand.com/oauth/token?grant_type=client_credentials' ).

          DATA(lo_web_http_client_pres) = cl_web_http_client_manager=>create_by_http_destination( lo_http_destination_pres ) .

          "adding headers
          DATA(lo_web_http_request_pres) = lo_web_http_client_pres->get_http_request( ).
          lo_web_http_request_pres->set_header_fields( VALUE #(
          (  name = 'Authorization' value = 'basic' )
*        (  NAME = 'DataServiceVersion' VALUE = '2.0' )
          (  name = 'Accept' value = 'application/json' )
          (  name = 'token_type' value = 'bearer' )
           ) ).


          " GET CSRF token
*        LO_WEB_HTTP_CLIENT->GET_HTTP_REQUEST( )->SET_URI_PATH( I_URI_PATH = RELATIVE_URL ).
          lo_web_http_client_pres->get_http_request( )->set_authorization_basic( i_username = 'sb-b924b7f4-d854-4c1d-b702-76fa16f90314!b303703|ads-xsappname!b65488'
          i_password = '067e266a-f22d-406e-966d-d68bff442dc7$e52Zq91IbnUxtS9FfyHGWrGp1Ma1gpL9fjvR5Co_7o8=' ).
          lo_web_http_client_pres->get_http_request( )->set_header_fields( http_header_fields ).


          DATA(http_response_pres) = lo_web_http_client_pres->execute( if_web_http_client=>post ).  "--> works
          DATA(http_status_code_pres) = http_response_pres->get_status( ).
          DATA(x_csrf_token_pres) =  http_response_pres->get_header_field( 'x-csrf-token' ).


          DATA(cookies_pres) = http_response_pres->get_cookies(  ).
          DATA(http_response_body_pres) =  http_response_pres->get_text( ).

          http_header_fields = VALUE #( ( name = if_web_http_header=>accept value = |application/json| )
                                ( name = 'x-csrf-token' value =  x_csrf_token_pres )
                                ).
          LOOP AT cookies_pres ASSIGNING FIELD-SYMBOL(<fs_cookies_pres>).
            lo_web_http_client_pres->get_http_request(  )->set_cookie( i_name = <fs_cookies_pres>-name i_path = <fs_cookies_pres>-path i_value = <fs_cookies_pres>-value
                                                           i_domain = <fs_cookies_pres>-domain i_expires = <fs_cookies_pres>-expires i_secure = <fs_cookies_pres>-secure ).
          ENDLOOP.
          lo_web_http_client_pres->get_http_request( )->set_header_fields( http_header_fields ).

          "set request method and execute request
          DATA(lo_web_http_response_pres) = lo_web_http_client_pres->execute( if_web_http_client=>get ).
          DATA(bearer_pres) = lo_web_http_response_pres->get_header_field( 'access_token' ).
          DATA(lv_response_pres) = lo_web_http_response_pres->get_text( ).
          DATA(lv_header_ipd) = lo_web_http_response_pres->get_header_field( i_name = 'access_token' ).

        CATCH cx_http_dest_provider_error cx_web_http_client_error cx_web_message_error.
          "error handling
      ENDTRY.

      SPLIT lv_response_pres AT ',' INTO TABLE DATA(itab_pres).

      LOOP AT itab_pres INTO DATA(ls_tab_pres).

        IF sy-tabix EQ 1.
          SHIFT ls_tab_pres BY 17 PLACES LEFT.     "Deleting {"access_token":"
*        SHIFT LS_TAB by 1 places RIGHT.
          DATA(w_len_pres) = strlen( ls_tab_pres ).
          w_len_pres = w_len_pres - 1.
*        subtract 1 from W_LEN.
          DATA(lv_token_pres) = ls_tab_pres+0(w_len_pres).
*        DATA(Bearer_token) = 'Bearer' <token>
          CONCATENATE 'Bearer' lv_token_pres INTO DATA(bearer_token_pres) SEPARATED BY space.

        ENDIF.

      ENDLOOP.

      DATA lv_form_name TYPE string.
      TRY.
          DATA(lv_system_url) = cl_abap_context_info=>get_system_url( ).
        CATCH cx_abap_context_info_error.
          "handle exception
      ENDTRY.

      " Route based on your specific tenant IDs for DEV and QAS
      IF lv_system_url CS 'my414791' OR lv_system_url CS 'my414896'.        "DEV & QAS
        lv_form_name = 'ZHIMS_DOC_NEPHROLOGY_DEV'.
      ELSEIF lv_system_url CS 'my414054'.                                   "PRD
        lv_form_name = COND #( WHEN ls_patreg-zloc_detl = 'KOLKATA'         "Added by Ishani Jana
                                THEN 'ZHIMS_DOC_NEPHROLOGY'
                               WHEN ls_patreg-zloc_detl = 'SILIGURI'
                                THEN 'ZSL_NEPHROLOGY' ).
      ELSE.
        " Fallback in case of unexpected tenant execution
        lv_form_name = 'ZHIMS_DOC_NEPHROLOGY'.
      ENDIF.

      " Dynamically construct the endpoint string (Note the shorter URL path here)
      DATA(lv_endpoint) = |https://adsrestapi-formsprocessing.cfapps.us10.hana.ondemand.com/v1/forms/{ lv_form_name }|.

      TRY.
          "create http destination by url; API endpoint for API sandbox
*          DATA(LO_HTTP_DESTINATION2_PRES) =
*            CL_HTTP_DESTINATION_PROVIDER=>CREATE_BY_URL( 'https://adsrestapi-formsprocessing.cfapps.us10.hana.ondemand.com/v1/forms/ZHIMS_DOC_NEPHROLOGY' ).

          DATA(lo_http_destination2_pres) = cl_http_destination_provider=>create_by_url( i_url = lv_endpoint ).

          "create HTTP client by destination
          DATA(lo_web_http_client2_pres) = cl_web_http_client_manager=>create_by_http_destination( lo_http_destination2_pres ) .

          "adding headers
          DATA(lo_web_http_request2_pres) = lo_web_http_client2_pres->get_http_request( ).
          lo_web_http_request2_pres->set_header_fields( VALUE #(
          (  name = if_web_http_header=>authorization value = bearer_token_pres )
          (  name = 'TPUSER' value = 'sb-b924b7f4-d854-4c1d-b702-76fa16f90314!b303703|ads-xsappname!b65488' )
          (  name = 'TPPASSWORD' value = '067e266a-f22d-406e-966d-d68bff442dc7$e52Zq91IbnUxtS9FfyHGWrGp1Ma1gpL9fjvR5Co_7o8=' )
          (  name = 'DataServiceVersion' value = '2.0' )
          (  name = if_web_http_header=>accept value = 'application/json' )
           ) ).

          "set request method and execute request
          DATA(lo_web_http_response2_pres) = lo_web_http_client2_pres->execute( if_web_http_client=>get ).
          DATA(lv_response2_pres) = lo_web_http_response2_pres->get_text( ).


          DATA lr_data_pres TYPE REF TO data.
          lr_data_pres = /ui2/cl_json=>generate(
            json        = lv_response2_pres
            pretty_name = /ui2/cl_json=>pretty_mode-camel_case
          ).
          IF lr_data_pres IS BOUND.
            ASSIGN lr_data_pres->* TO FIELD-SYMBOL(<data3>).
            __json2abap(
              EXPORTING
                ir_input_data = <data3>
              CHANGING
                cr_abap_data  = rs_form
            ).

          ENDIF.
        CATCH cx_http_dest_provider_error cx_web_http_client_error cx_web_message_error.
          "error handling
      ENDTRY.

*      DATA LV_FORM_NAME TYPE STRING.
*      TRY.
*          LV_SYSTEM_URL = CL_ABAP_CONTEXT_INFO=>GET_SYSTEM_URL( ).
*        CATCH CX_ABAP_CONTEXT_INFO_ERROR.
*          "handle exception
*      ENDTRY.

      " Route based on your specific tenant IDs for DEV and QAS
      IF lv_system_url CS 'my414791' OR lv_system_url CS 'my414896'.    "DEV & QAS
        lv_form_name = 'ZHIMS_DOC_NEPHROLOGY_DEV'.
      ELSEIF lv_system_url CS 'my414054'.                               "PRD
        lv_form_name = COND #( WHEN ls_patreg-zloc_detl = 'KOLKATA'     "Added by Ishani Jana
                                THEN 'ZHIMS_DOC_NEPHROLOGY'
                               WHEN ls_patreg-zloc_detl = 'SILIGURI'
                                THEN 'ZSL_NEPHROLOGY' ).
      ELSE.
        " Fallback in case of unexpected tenant execution
        lv_form_name = 'ZHIMS_DOC_NEPHROLOGY'.
      ENDIF.

      " Dynamically construct the endpoint string using string templates
      lv_endpoint = |https://adsrestapi-formsprocessing.cfapps.us10.hana.ondemand.com/v1/forms/{ lv_form_name }/templates/{ lv_form_name }|.

      TRY.
*          "create http destination by url; API endpoint for API sandbox
*          DATA(lo_http_destination3_pres) =
*    cl_http_destination_provider=>create_by_url( 'https://adsrestapi-formsprocessing.cfapps.us10.hana.ondemand.com/v1/forms/ZHIMS_DOC_NEPHROLOGY/templates/ZHIMS_DOC_NEPHROLOGY' ).

          " Create the HTTP destination
          DATA(lo_http_destination3_pres) = cl_http_destination_provider=>create_by_url( i_url = lv_endpoint ).

          "create HTTP client by destination
          DATA(lo_web_http_client3_pres) = cl_web_http_client_manager=>create_by_http_destination( lo_http_destination3_pres ) .

          "adding headers
          DATA(lo_web_http_request3_pres) = lo_web_http_client3_pres->get_http_request( ).
          lo_web_http_request3_pres->set_header_fields( VALUE #(
          (  name = 'Authorization' value = bearer_token_pres )
          (  name = 'TPUSER' value = 'sb-b924b7f4-d854-4c1d-b702-76fa16f90314!b303703|ads-xsappname!b65488' )
          (  name = 'TPPASSWORD' value = '067e266a-f22d-406e-966d-d68bff442dc7$e52Zq91IbnUxtS9FfyHGWrGp1Ma1gpL9fjvR5Co_7o8=' )
          (  name = 'DataServiceVersion' value = '2.0' )
          (  name = 'Accept' value = 'application/json' )
          (  name = 'Content-Type' value = 'application/json' )
           ) ).

          TRY.
              lo_web_http_request3_pres->set_text( '{"changeNotAllowed":false,"embedFont":0,"formLocale":"en_US","printQueue":"PRINT_QUEUE","formType":"print","printNotAllowed":false,"taggedPdf":1,"xdpTemplate":"YY1_ZPHARMACY_SALE/YY1_ZPHARMACY_SALE"}' ).
            CATCH  cx_web_message_error   INTO DATA(lx_msg_error_pres).

          ENDTRY.
          "set request method and execute request
          TRY.
              DATA(lo_web_http_response3_pres) = lo_web_http_client3_pres->execute( if_web_http_client=>get ).
            CATCH cx_web_http_client_error  INTO DATA(lx_httpclnt_pres).

          ENDTRY.
          DATA(lv_response3_pres) = lo_web_http_response3_pres->get_text( ).
*        data(lv_xml) = cl_web_http_utility=>encode_base64( LO_WEB_HTTP_RESPONSE3 )

        CATCH cx_http_dest_provider_error cx_web_http_client_error cx_web_message_error.
          "error handling
      ENDTRY.

      DATA lr_data4 TYPE REF TO data.
      lr_data4 = /ui2/cl_json=>generate(
        json        = lv_response3_pres
        pretty_name = /ui2/cl_json=>pretty_mode-camel_case
      ).
      IF lr_data4 IS BOUND.
        ASSIGN lr_data4->* TO FIELD-SYMBOL(<data4>).
        __json2abap(
          EXPORTING
            ir_input_data = <data4>
          CHANGING
            cr_abap_data  = rs_template
        ).
      ENDIF.
**********************************************************************
      TRY.
          cl_fp_ads_util=>render_pdf(
            EXPORTING
              iv_locale       = 'en_US'
*             iv_pq_name      = 'PRINT_QUEUE'
              iv_xml_data     = ls_output_pres
              iv_xdp_layout   = rs_template-xdp_template
              is_options      = VALUE #(
                trace_level = 4 "Use 0 in production environment
              )
            IMPORTING
              ev_trace_string = DATA(lv_trace)
              ev_pdf          = DATA(lv_pdf)
*             ev_pages        = DATA(lv_pages)
          ).

        CATCH cx_fp_ads_util.
          "handle exception
      ENDTRY.

      <fs_presc_nephro_pdf>-attachment = lv_pdf.
      <fs_presc_nephro_pdf>-mimetype = 'APPLICATION/PDF'.

      CONCATENATE 'Prescription' <fs_presc_nephro_pdf>-opdbill  '.PDF' INTO <fs_presc_nephro_pdf>-filename.


*      MODIFY it_presc_nephro FROM <fs_presc_nephro_pdf> TRANSPORTING attachment mimetype filename WHERE zuid EQ <fs_presc_nephro_pdf>-zuid.
*      MODIFY ENTITIES OF zhims_i_presc_nephro IN LOCAL MODE
*      ENTITY ZhimsIPrescNephro
*      UPDATE FIELDS ( attachment mimetype filename  )
*      WITH CORRESPONDING #( it_presc_nephro )
*      REPORTED DATA(report_pdf)
*      FAILED DATA(failed_pdf).

      MODIFY ENTITIES OF zhims_i_presc_nephro IN LOCAL MODE
      ENTITY zhimsiprescnephro
      UPDATE FIELDS (  attachment mimetype filename )
      WITH CORRESPONDING #( it_presc_nephro )
      REPORTED DATA(report_pdf)
      FAILED DATA(failed_pdf).

*    "Read changed data for action result
      READ ENTITIES OF zhims_i_presc_nephro IN LOCAL MODE
      ENTITY zhimsiprescnephro
      ALL FIELDS WITH
      CORRESPONDING #( keys )
      RESULT DATA(dis).

      result = VALUE #( FOR diss IN dis
               ( %tky   = diss-%tky
                 %param = diss ) ).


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

  METHOD earlynumbering_cba_child.
    SELECT opdbill, slno, zuid FROM zpresc_nemed_d
       FOR ALL ENTRIES IN @entities
       WHERE opdbill = @entities-opdbill
       AND zuid = @entities-zuid
        INTO TABLE @DATA(lt_tab).
    DATA lv_itemno TYPE zopd_doc_ser-slno.
    DATA lv_s TYPE zopd_doc_ser-slno.
    DATA(lt_final_keys) = entities.
    LOOP AT lt_final_keys INTO DATA(ls_final_key) .

      SELECT MAX( slno ) FROM zpresc_neph_med
       WHERE opd_bill = @ls_final_key-opdbill
       AND zuid = @ls_final_key-zuid
       INTO @DATA(lv_itemno_db).

      SELECT MAX( slno ) FROM @lt_tab AS itemkeys
       WHERE opdbill = @ls_final_key-opdbill
       AND zuid = @ls_final_key-zuid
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

*        ls_item-slno = lv_itemno.  //sks
        ls_item-opdbill = ls_final_key-opdbill.
        ls_item-zuid = ls_final_key-zuid.
        APPEND VALUE #( %cid = ls_item-%cid  %is_draft = ls_item-%is_draft %key = ls_item-%key  ) TO mapped-zhims_i_nephro_med.

      ENDLOOP.
      CLEAR : lv_itemno_db.
    ENDLOOP.
  ENDMETHOD.


**************Started By Sandeep********************************************************
  METHOD fetchdata.

    READ ENTITIES OF zhims_i_presc_nephro IN LOCAL MODE
            ENTITY zhimsiprescnephro
            ALL FIELDS WITH
            CORRESPONDING #( keys ) RESULT DATA(it_data).

    LOOP AT it_data INTO DATA(wa_data).

      IF it_data[ 1 ]-predata = 'Yes'.

        SELECT patient_id FROM zopd_bill
        FOR ALL ENTRIES IN @keys
          WHERE opd_bill = @keys-opdbill
          INTO  @DATA(it_pat).
        ENDSELECT.

        SELECT * FROM zpresc_nephro
        WHERE patientid = @it_pat
        INTO TABLE @DATA(it_card).

        SORT it_card BY zcreatedat DESCENDING.

        READ TABLE it_card INDEX 1 INTO DATA(ls_card).

**-------------Child -----------------------------*

        READ ENTITIES OF zhims_i_presc_nephro IN LOCAL MODE
        ENTITY zhimsiprescnephro BY \_child
        ALL FIELDS
        WITH CORRESPONDING #( keys )
        RESULT DATA(lt_child).


        SELECT * FROM zpresc_neph_med
        WHERE opd_bill = @ls_card-opd_bill
        INTO TABLE @DATA(it_item).

        SORT it_item BY slno ASCENDING.

**---------------------------------------Parent --------------------------------------
        MODIFY ENTITIES OF zhims_i_presc_nephro IN LOCAL MODE
           ENTITY zhimsiprescnephro
           UPDATE FIELDS ( chiefcomp histprstill allergy painscrn painscore painmanage pastmedhist familyhist
                         socialhist currmedi nutrition appearance mgescrotum mgepennm mgeprostnm mgeabn chestbrenm
                         chestshapepnm chestabn fgegentnm fgedischarge fgecervix fgeuterus fgeadenexa fgeabn
                         pfdiagnosis treatinves treatmain remarks ifothers followdate )


           WITH VALUE #( ( %key      = wa_data-%key
                           %is_draft = wa_data-%is_draft



                        chiefcomp                = ls_card-chief_comp
                        histprstill              = ls_card-hist_prst_ill
                        allergy                  = ls_card-allergy
                        painscrn                 = ls_card-pain_scrn
                        painscore                = ls_card-pain_score
                        painmanage               = ls_card-pain_manage
                        pastmedhist              = ls_card-past_med_hist
                        familyhist               = ls_card-family_hist
                        socialhist               = ls_card-social_hist
                        currmedi                 = ls_card-curr_medi
                        nutrition                = ls_card-nutrition
                        appearance               = ls_card-appearance
                        mgescrotum               = ls_card-mge_scrotum
                        mgepennm                 = ls_card-mge_pen_nm
                        mgeprostnm               = ls_card-mge_prost_nm
                        mgeabn                   = ls_card-mge_abn
                        chestbrenm               = ls_card-chest_bre_nm
                        chestshapepnm            = ls_card-chest_shape_pnm
                        chestabn                 = ls_card-chest_abn
                        fgegentnm                = ls_card-fge_gent_nm
                        fgedischarge             = ls_card-fge_discharge
                        fgecervix                = ls_card-fge_cervix
                        fgeuterus                = ls_card-fge_uterus
                        fgeadenexa               = ls_card-fge_adenexa
                        fgeabn                   = ls_card-fge_abn
                        pfdiagnosis              = ls_card-pf_diagnosis
                        treatinves               = ls_card-treat_inves
                        treatmain                = ls_card-treat_main
                        remarks                  = ls_card-remarks
                        ifothers                 = ls_card-ifother
                        followdate               = ls_card-followdate

             %control  = VALUE #(

                         chiefcomp               = if_abap_behv=>mk-on
                         histprstill             = if_abap_behv=>mk-on
                         allergy                 = if_abap_behv=>mk-on
                         painscrn                = if_abap_behv=>mk-on
                         painscore               = if_abap_behv=>mk-on
                         painmanage              = if_abap_behv=>mk-on
                         pastmedhist             = if_abap_behv=>mk-on
                         familyhist              = if_abap_behv=>mk-on
                         socialhist              = if_abap_behv=>mk-on
                         currmedi                = if_abap_behv=>mk-on
                         nutrition               = if_abap_behv=>mk-on
                         appearance              = if_abap_behv=>mk-on
                         mgescrotum              = if_abap_behv=>mk-on
                         mgepennm                = if_abap_behv=>mk-on
                         mgeprostnm              = if_abap_behv=>mk-on
                         mgeabn                  = if_abap_behv=>mk-on
                         chestbrenm              = if_abap_behv=>mk-on
                         chestshapepnm           = if_abap_behv=>mk-on
                         chestabn                = if_abap_behv=>mk-on
                         fgegentnm               = if_abap_behv=>mk-on
                         fgedischarge            = if_abap_behv=>mk-on
                         fgecervix               = if_abap_behv=>mk-on
                         fgeuterus               = if_abap_behv=>mk-on
                         fgeadenexa              = if_abap_behv=>mk-on
                         fgeabn                  = if_abap_behv=>mk-on
                         pfdiagnosis             = if_abap_behv=>mk-on
                         treatinves              = if_abap_behv=>mk-on
                         treatmain               = if_abap_behv=>mk-on
                         remarks                 = if_abap_behv=>mk-on
                         ifothers                = if_abap_behv=>mk-on
                         followdate              = if_abap_behv=>mk-on
                           )
                           )
                           ).

*-----------------------------WORKING CODE -------------------------------------------*

        LOOP AT it_item INTO DATA(ls_item).
          READ TABLE lt_child INTO DATA(ls_child) WITH KEY opdbill = ls_item-opd_bill.

          ls_child-%is_draft  = '01'.
          ls_child-zuid      = wa_data-zuid.
          ls_child-opdbill   = wa_data-opdbill.
          ls_child-slno       = ls_item-slno.
          ls_child-medcinname = ls_item-medcinname.
          ls_child-route      = ls_item-route.
          ls_child-dosage     = ls_item-dosage.
          ls_child-value      = ls_item-value.
          ls_child-duration   = ls_item-duration.
          ls_child-zwhen      = ls_item-zwhen.
          ls_child-note       = ls_item-note.
          ls_child-medcinname = ls_item-medcinname.
          APPEND ls_child TO lt_child.

          CLEAR: ls_child,ls_item.

        ENDLOOP.

        " Assuming you already have wa_data (parent) and lt_child (table of child records)

        MODIFY ENTITIES OF zhims_i_presc_nephro IN LOCAL MODE
          ENTITY zhimsiprescnephro
            CREATE BY \_child
              AUTO FILL CID
              FIELDS ( medcinname route dosage value duration zwhen note )
              WITH VALUE #(
                FOR ls_c IN lt_child
                  ( %is_draft = if_abap_behv=>mk-on
                    %key      = wa_data-%key          " parent key
                    %target   = VALUE #(
                      ( %is_draft = if_abap_behv=>mk-on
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
*    DATA permission_request TYPE STRUCTURE FOR PERMISSIONS REQUEST zhims_i_presc_nephro.
*    DATA reported_patient LIKE LINE OF reported-zhimsiprescnephro.
*    DATA(description_permission_request) = CAST cl_abap_structdescr( cl_abap_typedescr=>describe_by_data_ref( REF #( permission_request-%field ) ) ).
*    DATA(components_permission_request) = description_permission_request->get_components(  ).
*
*    LOOP AT components_permission_request INTO DATA(component_permission_request).
*      permission_request-%field-(component_permission_request-name) = if_abap_behv=>mk-on.
*    ENDLOOP.
*
*    " Get current field values
*    READ ENTITIES OF zhims_i_presc_nephro IN LOCAL MODE
*    ENTITY zhimsiprescnephro
*      ALL FIELDS
*      WITH CORRESPONDING #( keys )
*      RESULT DATA(entities).
*
*    LOOP AT entities INTO DATA(entity).
*
*      GET PERMISSIONS ONLY INSTANCE FEATURES ENTITY zhims_i_presc_nephro
*                FROM VALUE #( ( %key = entity-%key  ) )
*                REQUEST permission_request
*                RESULT DATA(permission_result)
*                FAILED DATA(failed_permission_result)
*                REPORTED DATA(reported_permission_result).
*
*      LOOP AT components_permission_request INTO component_permission_request.
*
*        "permission result for instances (field ( features : instance ) MandFieldInstfeat;) is stored in an internal table.
*        "So we have to retrieve the information for the current entity
*        "whereas the global information (field ( mandatory ) MandFieldBdef;) is stored in a structure
*
*        IF ( permission_result-instances[ KEY entity opdbill = entity-opdbill zuid = entity-zuid   ]-%field-(component_permission_request-name) = if_abap_behv=>fc-f-mandatory OR
*             permission_result-global-%field-(component_permission_request-name) = if_abap_behv=>fc-f-mandatory ) AND
*             entity-(component_permission_request-name) IS INITIAL.
*
*          APPEND VALUE #( %tky = entity-%tky ) TO failed-zhimsiprescnephro.
*
*          "since %element-(component_permission_request-name) = if_abap_behv=>mk-on could not be added using a VALUE statement
*          "add the value via assigning value to the field of a structure
*
*          CLEAR reported_patient.
*          reported_patient-%tky = entity-%tky.
*          reported_patient-%element-(component_permission_request-name) = if_abap_behv=>mk-on.
*          DATA(error_name) = CONV sxco_ad_object_name(  component_permission_request-name ).
*          DATA(error_lable) = CONV string( '' ).
*          TRY.
*              error_lable = xco_cp_abap_repository=>object->dtel->for( |{ component_permission_request-name }| )->content( )->get_heading_field_label(  )-text.
*            CATCH cx_root.
*              error_lable = error_name.
*          ENDTRY.
*          reported_patient-%msg = new_message_with_text(
*                                                           severity = if_abap_behv_message=>severity-error
*                                                           text       = |Mandatory field { error_lable } is Empty| ).
**        REPORTED_PHAR_BILL_LI-%MSG = conv c( 'test |{ component_permission_request-name }|').
*
*          APPEND reported_patient  TO reported-zhimsiprescnephro.
*
*        ENDIF.
*      ENDLOOP.
*
*    ENDLOOP.
  ENDMETHOD.

ENDCLASS.
