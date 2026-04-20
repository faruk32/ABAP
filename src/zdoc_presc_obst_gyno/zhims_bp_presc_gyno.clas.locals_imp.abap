CLASS lhc_zhims_i_gyno_med DEFINITION INHERITING FROM cl_abap_behavior_handler.

  PRIVATE SECTION.

    METHODS mandatory_field_check FOR VALIDATE ON SAVE
      IMPORTING keys FOR zhims_i_gyno_med~mandatory_field_check.

ENDCLASS.

CLASS lhc_zhims_i_gyno_med IMPLEMENTATION.

  METHOD mandatory_field_check.
    DATA permission_request TYPE STRUCTURE FOR PERMISSIONS REQUEST zhims_i_gyno_med.
    DATA reported_patient LIKE LINE OF reported-zhims_i_gyno_med.
    DATA(description_permission_request) = CAST cl_abap_structdescr( cl_abap_typedescr=>describe_by_data_ref( REF #( permission_request-%field ) ) ).
    DATA(components_permission_request) = description_permission_request->get_components(  ).

    LOOP AT components_permission_request INTO DATA(component_permission_request).
      permission_request-%field-(component_permission_request-name) = if_abap_behv=>mk-on.
    ENDLOOP.

    " Get current field values
    READ ENTITIES OF zhims_i_presc_gyno IN LOCAL MODE
    ENTITY zhims_i_gyno_med
      ALL FIELDS
      WITH CORRESPONDING #( keys )
      RESULT DATA(entities).

    LOOP AT entities INTO DATA(entity).

      GET PERMISSIONS ONLY INSTANCE FEATURES ENTITY zhims_i_gyno_med
                FROM VALUE #( ( %key = entity-%key  ) )
                REQUEST permission_request
                RESULT DATA(permission_result)
                FAILED DATA(failed_permission_result)
                REPORTED DATA(reported_permission_result).

      LOOP AT components_permission_request INTO component_permission_request.

        "permission result for instances (field ( features : instance ) MandFieldInstfeat;) is stored in an internal table.
        "So we have to retrieve the information for the current entity
        "whereas the global information (field ( mandatory ) MandFieldBdef;) is stored in a structure

        IF ( permission_result-instances[ KEY entity opdbill = entity-opdbill zuid = entity-zuid  ]-%field-(component_permission_request-name) = if_abap_behv=>fc-f-mandatory OR
             permission_result-global-%field-(component_permission_request-name) = if_abap_behv=>fc-f-mandatory ) AND
             entity-(component_permission_request-name) IS INITIAL.

          APPEND VALUE #( %tky = entity-%tky ) TO failed-zhims_i_gyno_med.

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

          APPEND reported_patient  TO reported-zhims_i_gyno_med.

        ENDIF.
      ENDLOOP.

    ENDLOOP.
  ENDMETHOD.

ENDCLASS.

CLASS lhc_zhimsiprescgyno DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.

    METHODS get_global_authorizations FOR GLOBAL AUTHORIZATION
      IMPORTING REQUEST requested_authorizations FOR zhimsiprescgyno RESULT result.
    METHODS get_instance_features FOR INSTANCE FEATURES
      IMPORTING keys REQUEST requested_features FOR zhimsiprescgyno RESULT result.

    METHODS print FOR MODIFY
      IMPORTING keys FOR ACTION zhimsiprescgyno~print RESULT result.
    METHODS:  __json2abap
      IMPORTING
        ir_input_data TYPE data
      CHANGING
        cr_abap_data  TYPE data.

    METHODS setpredefined_data FOR DETERMINE ON MODIFY
      IMPORTING keys FOR zhimsiprescgyno~setpredefined_data.

    METHODS system_datetime FOR DETERMINE ON SAVE
      IMPORTING keys FOR zhimsiprescgyno~system_datetime.
    METHODS fetchpreviousdata FOR DETERMINE ON MODIFY
      IMPORTING keys FOR zhimsiprescgyno~fetchpreviousdata.
    METHODS mandatory_field_check FOR VALIDATE ON SAVE
      IMPORTING keys FOR zhimsiprescgyno~mandatory_field_check.
    METHODS earlynumbering_cba_child FOR NUMBERING
      IMPORTING entities FOR CREATE zhimsiprescgyno\_child.

ENDCLASS.

CLASS lhc_zhimsiprescgyno IMPLEMENTATION.

  METHOD get_global_authorizations.
    TRY.
        DATA(lv_user_bp) = cl_abap_context_info=>get_user_business_partner_id( ).
      CATCH cx_abap_context_info_error.
        ""handle exception
    ENDTRY.
    SELECT SINGLE * FROM zauth_admin_tab
    WHERE appname = 'OBG_GYNO'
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

  METHOD get_instance_features.

**************************************************************************

*    READ ENTITIES OF zhims_i_presc_gyno IN LOCAL MODE
*       ENTITY zhimsiprescgyno
*       FIELDS ( HosRequir FollowReq )
*       WITH CORRESPONDING #( keys )
*       RESULT DATA(lt_data).

*    result = VALUE #( FOR ls_result IN lt_data (
*    %tky = ls_result-%tky
*    %features-%field-FollowReq = COND #( WHEN
*         ls_result-HosRequir =  'NO'
*         THEN if_abap_behv=>fc-f-mandatory
*         ELSE if_abap_behv=>fc-f-read_only ) ) ).

*    LOOP AT lt_data ASSIGNING FIELD-SYMBOL(<fs>).
*
*      APPEND VALUE #(
*        %tky = <fs>-%tky
*
*        %field-FollowReq =
*          COND #( WHEN
*            <fs>-HosRequir = 'NO'
*            THEN if_abap_behv=>fc-f-mandatory
*            ELSE if_abap_behv=>fc-f-read_only )
*
*        %field-FollowDate =
*          COND #(
*             WHEN  <fs>-HosRequir = 'NO' AND
*                   <fs>-FollowReq = 'YES'
*            THEN if_abap_behv=>fc-f-mandatory
*            ELSE if_abap_behv=>fc-f-read_only )
*
*      ) TO result.
*
*    ENDLOOP.
**************************************************************************
    TRY.
        DATA(lv_user_bp) = cl_abap_context_info=>get_user_business_partner_id( ).
      CATCH cx_abap_context_info_error.
        "handle exception
    ENDTRY.

    SELECT SINGLE * FROM zauth_admin_tab
    WHERE appname = 'OBG_GYNO'
    AND userid = @lv_user_bp
    INTO @DATA(ls_auth_seritem).

    READ ENTITIES OF zhims_i_presc_gyno IN LOCAL MODE
    ENTITY zhimsiprescgyno ALL FIELDS WITH
    CORRESPONDING #( keys ) RESULT DATA(lt_gyno).
    LOOP AT  lt_gyno INTO DATA(ls_gyno).

      APPEND VALUE #(
    %tky = ls_gyno-%tky

  %field-followreq = COND #( WHEN ls_gyno-hosrequir = 'NO'
                                THEN if_abap_behv=>fc-f-mandatory
                                ELSE if_abap_behv=>fc-f-read_only )

 %field-followdate = COND #( WHEN  ls_gyno-hosrequir = 'NO' AND ls_gyno-followreq = 'YES'
                                THEN if_abap_behv=>fc-f-mandatory
                                ELSE if_abap_behv=>fc-f-read_only )

   %action-edit  = COND #( WHEN ls_auth_seritem-updateflag IS NOT INITIAL
                                   THEN if_abap_behv=>fc-o-enabled
                                   ELSE if_abap_behv=>fc-o-disabled )
    %action-print  = COND #( WHEN ls_gyno-%is_draft = if_abap_behv=>mk-off AND ls_auth_seritem-readflag IS NOT INITIAL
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

    TYPES: BEGIN OF st_row1,
             external_text TYPE string,
           END OF st_row1,
           BEGIN OF st_row2,
             external_value TYPE string,
           END OF st_row2,
           BEGIN OF st_row3,
             urethral_text TYPE string,
           END OF st_row3,
           BEGIN OF st_row4,
             urethral_value TYPE string,
           END OF st_row4,
           BEGIN OF st_row5,
             urethra_text TYPE string,
           END OF st_row5,
           BEGIN OF st_row6,
             urethra_value TYPE string,
           END OF st_row6,
           BEGIN OF st_row7,
             vagina_text TYPE string,
           END OF st_row7,
           BEGIN OF st_row8,
             vagina_value TYPE string,
           END OF st_row8,
           BEGIN OF st_row9,
             cervix_text TYPE string,
           END OF st_row9,
           BEGIN OF st_row10,
             cervix_value TYPE string,
           END OF st_row10,
           BEGIN OF st_row11,
             bladder_text TYPE string,
           END OF st_row11,
           BEGIN OF st_row12,
             bladder_value TYPE string,
           END OF st_row12,
           BEGIN OF st_row13,
             uterus_text TYPE string,
           END OF st_row13,
           BEGIN OF st_row14,
             uterus_value TYPE string,
           END OF st_row14,
           BEGIN OF st_row15,
             adnexa_text TYPE string,
           END OF st_row15,
           BEGIN OF st_row16,
             adnexa_value TYPE string,
           END OF st_row16,
           BEGIN OF st_row17,
             anus_text TYPE string,
           END OF st_row17,
           BEGIN OF st_row18,
             anus_value TYPE string,
           END OF st_row18,
           BEGIN OF st_row19,
             digital_text TYPE string,
           END OF st_row19,
           BEGIN OF st_row20,
             digital_value TYPE string,
           END OF st_row20.

    TYPES: BEGIN OF st_med_row,
             medi_name TYPE string,
             route     TYPE string,
             drug      TYPE string,
             dosage    TYPE string,
             value     TYPE string,
             duration  TYPE string,
             when      TYPE string,
             dose      TYPE string,
           END OF st_med_row.

    TYPES: BEGIN OF ty_note,
             notetxt   TYPE string,
             notevalue TYPE string,
           END OF ty_note.

    DATA : lt_med_row TYPE TABLE OF st_med_row,
           wa_med_row TYPE st_med_row,
           it_note    TYPE TABLE OF ty_note,
           wa_note    TYPE ty_note.
    DATA : lt_row1  TYPE TABLE OF st_row1,
           wa_row1  TYPE st_row1,
           lt_row2  TYPE TABLE OF st_row2,
           wa_row2  TYPE st_row2,
           lt_row3  TYPE TABLE OF st_row3,
           wa_row3  TYPE st_row3,
           lt_row4  TYPE TABLE OF st_row4,
           wa_row4  TYPE st_row4,
           lt_row5  TYPE TABLE OF st_row5,
           wa_row5  TYPE st_row5,
           lt_row6  TYPE TABLE OF st_row6,
           wa_row6  TYPE st_row6,
           lt_row7  TYPE TABLE OF st_row7,
           wa_row7  TYPE st_row7,
           lt_row8  TYPE TABLE OF st_row8,
           wa_row8  TYPE st_row8,
           lt_row9  TYPE TABLE OF st_row9,
           wa_row9  TYPE st_row9,
           lt_row10 TYPE TABLE OF st_row10,
           wa_row10 TYPE st_row10,
           lt_row11 TYPE TABLE OF st_row11,
           wa_row11 TYPE st_row11,
           lt_row12 TYPE TABLE OF st_row12,
           wa_row12 TYPE st_row12,
           lt_row13 TYPE TABLE OF st_row13,
           wa_row13 TYPE st_row13,
           lt_row14 TYPE TABLE OF st_row14,
           wa_row14 TYPE st_row14,
           lt_row15 TYPE TABLE OF st_row15,
           wa_row15 TYPE st_row15,
           lt_row16 TYPE TABLE OF st_row16,
           wa_row16 TYPE st_row16,
           lt_row17 TYPE TABLE OF st_row17,
           wa_row17 TYPE st_row17,
           lt_row18 TYPE TABLE OF st_row18,
           wa_row18 TYPE st_row18,
           lt_row19 TYPE TABLE OF st_row19,
           wa_row19 TYPE st_row19,
           lt_row20 TYPE TABLE OF st_row20,
           wa_row20 TYPE st_row20.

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
             menarch       TYPE string,
             mesntrual     TYPE string,
             dysmenorrhea  TYPE string,
             lmp           TYPE string,
             pap           TYPE string,
             contrap_n     TYPE string,
             contrap_y     TYPE string,
             obs_hist      TYPE string,
             abortion_n    TYPE string,
             abortion_y    TYPE string,
             ectopic_n     TYPE string,
             ectopic_y     TYPE string,
             molar_n       TYPE string,
             molar_y       TYPE string,
             iufd_n        TYPE string,
             iufd_y        TYPE string,
             lcb           TYPE string,
             pain_y        TYPE string,
             pain_n        TYPE string,
             pain_score    TYPE string,
             pain_scoretxt TYPE string,
             pain_m_n      TYPE string,
             pain_m_y      TYPE string,
             medi_hist     TYPE string,
             family_hist   TYPE string,
             social_hist   TYPE string,
             curr_medi     TYPE string,
             bp            TYPE string,
             temp          TYPE string,
             rr            TYPE string,
             pulse         TYPE string,
*             rhythm        TYPE string,
*             character     TYPE string,
             height        TYPE string,
             weight        TYPE string,
             bmi           TYPE string,
             spo2          TYPE string,
             capillary     TYPE string,
             headcircum    TYPE string,
             bodysurf      TYPE string,
             phynote       TYPE string,
             appearance    TYPE string,
             nutrition     TYPE string,
             prognosis     TYPE string,
             mass_y        TYPE string,
             mass_n        TYPE string,
             hernia_y      TYPE string,
             hernia_n      TYPE string,
             organo_y      TYPE string,
             organo_n      TYPE string,
             scar_y        TYPE string,
             scar_n        TYPE string,
             others        TYPE string,
             appr_n        TYPE string,
             appr_ab       TYPE string,
             nipple_pre    TYPE string,
             nipple_abs    TYPE string,
             tender_pre    TYPE string,
             tender_abs    TYPE string,
             br_mass_pre   TYPE string,
             br_mass_ab    TYPE string,

             row1          TYPE STANDARD TABLE OF st_row1 WITH EMPTY KEY,
             row2          TYPE STANDARD TABLE OF st_row2 WITH EMPTY KEY,
             row3          TYPE STANDARD TABLE OF st_row3 WITH EMPTY KEY,
             row4          TYPE STANDARD TABLE OF st_row4 WITH EMPTY KEY,
             row5          TYPE STANDARD TABLE OF st_row5 WITH EMPTY KEY,
             row6          TYPE STANDARD TABLE OF st_row6 WITH EMPTY KEY,
             row7          TYPE STANDARD TABLE OF st_row7 WITH EMPTY KEY,
             row8          TYPE STANDARD TABLE OF st_row8 WITH EMPTY KEY,
             row9          TYPE STANDARD TABLE OF st_row9 WITH EMPTY KEY,
             row10         TYPE STANDARD TABLE OF st_row10 WITH EMPTY KEY,
             row11         TYPE STANDARD TABLE OF st_row11 WITH EMPTY KEY,
             row12         TYPE STANDARD TABLE OF st_row12 WITH EMPTY KEY,
             row13         TYPE STANDARD TABLE OF st_row13 WITH EMPTY KEY,
             row14         TYPE STANDARD TABLE OF st_row14 WITH EMPTY KEY,
             row15         TYPE STANDARD TABLE OF st_row15 WITH EMPTY KEY,
             row16         TYPE STANDARD TABLE OF st_row16 WITH EMPTY KEY,
             row17         TYPE STANDARD TABLE OF st_row17 WITH EMPTY KEY,
             row18         TYPE STANDARD TABLE OF st_row18 WITH EMPTY KEY,
             row19         TYPE STANDARD TABLE OF st_row19 WITH EMPTY KEY,
             row20         TYPE STANDARD TABLE OF st_row20 WITH EMPTY KEY,

             pfdiagons     TYPE string,
             treat_invs    TYPE string,
             med_row       TYPE STANDARD TABLE OF st_med_row WITH EMPTY KEY,
             note          TYPE TABLE OF ty_note WITH NON-UNIQUE DEFAULT KEY,
             treat_main    TYPE string,
             host_stay     TYPE string,
             remarks       TYPE string,
             ifoth         TYPE string,
             followdate    TYPE string,
             docname_f     TYPE string,
             degree        TYPE string,
             reg_no        TYPE string,
             hr_yes        TYPE string,
             hr_no         TYPE string,
             date          TYPE string,
             time          TYPE string,
             signature     TYPE xstring,

           END OF st_xml.

    DATA : lt_xml TYPE STANDARD TABLE OF st_xml,
           wa_xml TYPE st_xml.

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

    READ ENTITIES OF zhims_i_presc_gyno IN LOCAL MODE
    ENTITY zhimsiprescgyno
    ALL FIELDS
    WITH CORRESPONDING #(  keys )
    RESULT DATA(it_presc_gyno).

    READ ENTITIES OF zhims_i_presc_gyno IN LOCAL MODE
    ENTITY zhimsiprescgyno BY \_child
    ALL FIELDS
    WITH CORRESPONDING #( it_presc_gyno )
    RESULT DATA(it_gyno_med).

    LOOP AT it_presc_gyno ASSIGNING FIELD-SYMBOL(<fs_presc_gyno_pdf>).
      SELECT SINGLE * FROM zhims_i_zopd_nursing_station WHERE opdbill = @<fs_presc_gyno_pdf>-opdbill INTO @DATA(ls_nurs_detl).
      SELECT SINGLE * FROM zopd_bill WHERE opd_bill = @<fs_presc_gyno_pdf>-opdbill INTO @DATA(ls_payer).
      SELECT SINGLE * FROM zclinic_book WHERE opd_id = @<fs_presc_gyno_pdf>-opdbill AND doctorid = @<fs_presc_gyno_pdf>-doctorid INTO @DATA(ls_clinic).
      SELECT SINGLE * FROM zpatient_reg
      WHERE customerid EQ @<fs_presc_gyno_pdf>-patientid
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
      wa_xml-opdbill        = <fs_presc_gyno_pdf>-opdbill.
*      wa_xml-patname        = ls_payer-pat_name.
      wa_xml-docname        = ls_clinic-docname.
      wa_xml-billdate       = ls_payer-zdate.
      wa_xml-uhid           = <fs_presc_gyno_pdf>-patientid.
      wa_xml-gender         = ls_patreg-zgender.
      wa_xml-vistdate       = ls_clinic-book_date.
      wa_xml-payername      = ls_payer-payername.
      wa_xml-chiefvalue     =  <fs_presc_gyno_pdf>-chiefcomp.
      wa_xml-present_his    = <fs_presc_gyno_pdf>-histprstill.
      wa_xml-allergy        = <fs_presc_gyno_pdf>-allergy.
      wa_xml-menarch        =  <fs_presc_gyno_pdf>-menarche.
      wa_xml-mesntrual      = <fs_presc_gyno_pdf>-mensthist.
      wa_xml-dysmenorrhea   = <fs_presc_gyno_pdf>-dysmenorrhea.
      wa_xml-lmp            = <fs_presc_gyno_pdf>-lmp.
      wa_xml-pap            = <fs_presc_gyno_pdf>-papsmear.
      IF <fs_presc_gyno_pdf>-contraception = 'YES'.
        wa_xml-contrap_y = '1'.
        wa_xml-contrap_n = '0'.
      ELSEIF <fs_presc_gyno_pdf>-contraception = 'NO'.
        wa_xml-contrap_y = '0'.
        wa_xml-contrap_n = '1'.
      ENDIF.
      wa_xml-obs_hist = <fs_presc_gyno_pdf>-obstetrichist.
      IF <fs_presc_gyno_pdf>-abortions = 'YES'.
        wa_xml-abortion_n = '0'.
        wa_xml-abortion_y = '1'.
      ELSEIF <fs_presc_gyno_pdf>-abortions = 'NO'.
        wa_xml-abortion_n = '1'.
        wa_xml-abortion_y = '0'.
      ENDIF.

      IF <fs_presc_gyno_pdf>-ectopicpreg = 'YES'.
        wa_xml-ectopic_n = '0'.
        wa_xml-ectopic_y = '1'.
      ELSEIF <fs_presc_gyno_pdf>-ectopicpreg = 'NO'.
        wa_xml-ectopic_n = '1'.
        wa_xml-ectopic_y = '0'.
      ENDIF.

      IF <fs_presc_gyno_pdf>-molarpreg = 'YES'.
        wa_xml-molar_n = '0'.
        wa_xml-molar_y = '1'.
      ELSEIF <fs_presc_gyno_pdf>-molarpreg = 'NO'.
        wa_xml-molar_n = '1'.
        wa_xml-molar_y = '0'.
      ENDIF.

      IF <fs_presc_gyno_pdf>-iufd = 'YES'.
        wa_xml-iufd_n = '0'.
        wa_xml-iufd_y = '1'.
      ELSEIF <fs_presc_gyno_pdf>-iufd = 'NO'.
        wa_xml-iufd_n = '1'.
        wa_xml-iufd_y = '0'.
      ENDIF.
      wa_xml-lcb = <fs_presc_gyno_pdf>-lcb.
      IF <fs_presc_gyno_pdf>-painscrn = 'YES'.
        wa_xml-pain_n        = '0'.
        wa_xml-pain_y        = '1'.
        wa_xml-pain_scoretxt = 'Pain Score:'.
        wa_xml-pain_score    = <fs_presc_gyno_pdf>-painscore.
      ELSEIF  <fs_presc_gyno_pdf>-painscrn = 'NO'.
        wa_xml-pain_n        = '1'.
        wa_xml-pain_y        = '0'.
      ENDIF.
      IF <fs_presc_gyno_pdf>-painmanage = 'YES'.
        wa_xml-pain_m_n      = '0'.
        wa_xml-pain_m_y      = '1'.
      ELSEIF <fs_presc_gyno_pdf>-painmanage = 'NO'.
        wa_xml-pain_m_n      = '1'.
        wa_xml-pain_m_y      = '0'.
      ENDIF.

      wa_xml-medi_hist = <fs_presc_gyno_pdf>-pastmedhist.
      wa_xml-family_hist = <fs_presc_gyno_pdf>-familyhist.
      wa_xml-social_hist = <fs_presc_gyno_pdf>-socialhist.
      wa_xml-curr_medi = <fs_presc_gyno_pdf>-currmedi.
      wa_xml-bp           = <fs_presc_gyno_pdf>-phybp.
      wa_xml-temp         = <fs_presc_gyno_pdf>-phytemp.
      wa_xml-rr = <fs_presc_gyno_pdf>-phyresp.
      wa_xml-pulse = <fs_presc_gyno_pdf>-phypulse.
*      wa_xml-rhythm = <fs_presc_gyno_pdf>-phyrhythm.
*      wa_xml-character = <fs_presc_gyno_pdf>-phycharacter.
      wa_xml-height = <fs_presc_gyno_pdf>-phyheight.
      wa_xml-weight = <fs_presc_gyno_pdf>-phyweight.
      wa_xml-bmi = <fs_presc_gyno_pdf>-phybmi.
      wa_xml-spo2 =       <fs_presc_gyno_pdf>-physpo2.
      wa_xml-capillary  = <fs_presc_gyno_pdf>-phycapillary.
      wa_xml-headcircum = <fs_presc_gyno_pdf>-phyheadcircum.
      wa_xml-bodysurf   = <fs_presc_gyno_pdf>-phybodysufr.
      wa_xml-phynote = <fs_presc_gyno_pdf>-phynote.

      wa_xml-appearance = <fs_presc_gyno_pdf>-genapper.

      wa_xml-nutrition = <fs_presc_gyno_pdf>-nutrition.
      wa_xml-prognosis = <fs_presc_gyno_pdf>-prognosis.

      IF <fs_presc_gyno_pdf>-abdmass = 'YES'.
        wa_xml-mass_y = '1'.
        wa_xml-mass_n = '0'.
      ELSEIF <fs_presc_gyno_pdf>-abdmass = 'YES'.
        wa_xml-mass_y = '0'.
        wa_xml-mass_n = '1'.
      ENDIF.

      IF <fs_presc_gyno_pdf>-abdhernia = 'YES'.
        wa_xml-hernia_y = '1'.
        wa_xml-hernia_n = '0'.
      ELSEIF <fs_presc_gyno_pdf>-abdhernia = 'NO'.
        wa_xml-hernia_y = '0'.
        wa_xml-hernia_n = '1'.
      ENDIF.

      IF <fs_presc_gyno_pdf>-abdorgano = 'YES'.
        wa_xml-organo_y = '1'.
        wa_xml-organo_n = '0'.
      ELSEIF <fs_presc_gyno_pdf>-abdorgano = 'NO'.
        wa_xml-organo_y = '0'.
        wa_xml-organo_n = '1'.
      ENDIF.

      IF <fs_presc_gyno_pdf>-abdscar = 'YES'.
        wa_xml-scar_y = '1'.
        wa_xml-scar_n = '0'.
      ELSEIF <fs_presc_gyno_pdf>-abdscar = 'NO'.
        wa_xml-scar_y = '0'.
        wa_xml-scar_n = '1'.
      ENDIF.
      wa_xml-others = <fs_presc_gyno_pdf>-abdoth.

      IF <fs_presc_gyno_pdf>-brstappr = 'NORMAL'.
        wa_xml-appr_n = '1'.
        wa_xml-appr_ab = '0'.
      ELSEIF <fs_presc_gyno_pdf>-brstappr = 'ABNORMAL'.
        wa_xml-appr_n = '0'.
        wa_xml-appr_ab = '1'.
      ENDIF.

      IF <fs_presc_gyno_pdf>-brstnipple = 'PRESENT'.
        wa_xml-nipple_pre = '1'.
        wa_xml-nipple_abs = '0'.
      ELSEIF <fs_presc_gyno_pdf>-brstnipple = 'ABSENT'.
        wa_xml-nipple_pre = '0'.
        wa_xml-nipple_abs = '1'.
      ENDIF.

      IF <fs_presc_gyno_pdf>-brsttender = 'PRESENT'.
        wa_xml-tender_pre = '1'.
        wa_xml-tender_abs = '0'.
      ELSEIF <fs_presc_gyno_pdf>-brsttender = 'ABSENT'.
        wa_xml-tender_pre = '0'.
        wa_xml-tender_abs = '1'.
      ENDIF.

      IF <fs_presc_gyno_pdf>-brstmass = 'PRESENT'.
        wa_xml-br_mass_pre = '1'.
        wa_xml-br_mass_pre = '0'.
      ELSEIF <fs_presc_gyno_pdf>-brstmass = 'ABSENT'.
        wa_xml-br_mass_pre = '0'.
        wa_xml-br_mass_pre = '1'.
      ENDIF.

      wa_row1-external_text = 'EXTERNAL GENITALIA'.
      wa_row2-external_value = <fs_presc_gyno_pdf>-extgenitalia.
      wa_row3-urethral_text = 'URETHRAL MEATUS'.
      wa_row4-urethral_value = <fs_presc_gyno_pdf>-urethralmeatus.
      wa_row5-urethra_text = 'URETHRA'.
      wa_row6-urethra_value = <fs_presc_gyno_pdf>-urethra.
      wa_row7-vagina_text = 'VAGINA'.
      wa_row8-vagina_value = <fs_presc_gyno_pdf>-vagina.
      wa_row9-cervix_text = 'CERVIX'.
      wa_row10-cervix_value = <fs_presc_gyno_pdf>-cervix.
      wa_row11-bladder_text = 'BLADDER'.
      wa_row12-bladder_value = <fs_presc_gyno_pdf>-bladder.
      wa_row13-uterus_text = 'UTERUS'.
      wa_row14-uterus_value = <fs_presc_gyno_pdf>-uterus.
      wa_row15-adnexa_text = 'ADNEXA'.
      wa_row16-adnexa_value = <fs_presc_gyno_pdf>-adnexa.
      wa_row17-anus_text = 'ANUS & PERINEUM'.
      wa_row18-anus_value = <fs_presc_gyno_pdf>-anusperineum.
      wa_row19-digital_text = 'DIGITAL RECTAL EXAMINATION'.
      wa_row20-digital_value = <fs_presc_gyno_pdf>-digirectal.

      APPEND wa_row1  TO  lt_row1.
      APPEND wa_row2  TO  lt_row2.
      APPEND wa_row3  TO  lt_row3.
      APPEND wa_row4  TO  lt_row4.
      APPEND wa_row5  TO  lt_row5.
      APPEND wa_row6  TO  lt_row6.
      APPEND wa_row7  TO  lt_row7.
      APPEND wa_row8  TO  lt_row8.
      APPEND wa_row9  TO  lt_row9.
      APPEND wa_row10 TO  lt_row10.
      APPEND wa_row11 TO  lt_row11.
      APPEND wa_row12 TO  lt_row12.
      APPEND wa_row13 TO  lt_row13.
      APPEND wa_row14 TO  lt_row14.
      APPEND wa_row15 TO  lt_row15.
      APPEND wa_row16 TO  lt_row16.
      APPEND wa_row17 TO  lt_row17.
      APPEND wa_row18 TO  lt_row18.
      APPEND wa_row19 TO  lt_row19.
      APPEND wa_row20 TO  lt_row20.
      MOVE-CORRESPONDING lt_row1    TO wa_xml-row1.
      MOVE-CORRESPONDING lt_row2    TO wa_xml-row2.
      MOVE-CORRESPONDING lt_row3    TO wa_xml-row3.
      MOVE-CORRESPONDING lt_row4    TO wa_xml-row4.
      MOVE-CORRESPONDING lt_row5    TO wa_xml-row5.
      MOVE-CORRESPONDING lt_row6    TO wa_xml-row6.
      MOVE-CORRESPONDING lt_row7    TO wa_xml-row7.
      MOVE-CORRESPONDING lt_row8    TO wa_xml-row8.
      MOVE-CORRESPONDING lt_row9    TO wa_xml-row9.
      MOVE-CORRESPONDING lt_row10    TO wa_xml-row10.
      MOVE-CORRESPONDING lt_row11    TO wa_xml-row11.
      MOVE-CORRESPONDING lt_row12    TO wa_xml-row12.
      MOVE-CORRESPONDING lt_row13    TO wa_xml-row13.
      MOVE-CORRESPONDING lt_row14    TO wa_xml-row14.
      MOVE-CORRESPONDING lt_row15    TO wa_xml-row15.
      MOVE-CORRESPONDING lt_row16    TO wa_xml-row16.
      MOVE-CORRESPONDING lt_row17    TO wa_xml-row17.
      MOVE-CORRESPONDING lt_row18    TO wa_xml-row18.
      MOVE-CORRESPONDING lt_row19    TO wa_xml-row19.
      MOVE-CORRESPONDING lt_row20    TO wa_xml-row20.

      wa_xml-pfdiagons = <fs_presc_gyno_pdf>-pfdiagnosis.
      wa_xml-treat_invs = <fs_presc_gyno_pdf>-treatinves.

      SORT : it_gyno_med BY slno ASCENDING.
      DATA(note_flag) = 1.
      LOOP AT it_gyno_med ASSIGNING FIELD-SYMBOL(<fs_presc_gyno_med>) .
        CONCATENATE <fs_presc_gyno_med>-medcinname '(' <fs_presc_gyno_med>-productstatus ')' INTO wa_med_row-medi_name SEPARATED BY space.
        wa_med_row-route = <fs_presc_gyno_med>-route.
        wa_med_row-drug = <fs_presc_gyno_med>-drup.
        wa_med_row-value = <fs_presc_gyno_med>-value.
        wa_med_row-dosage = <fs_presc_gyno_med>-dosage.
        wa_med_row-duration = <fs_presc_gyno_med>-duration.
        wa_med_row-when = <fs_presc_gyno_med>-zwhen.
        wa_med_row-dose = <fs_presc_gyno_med>-dose.
        IF <fs_presc_gyno_med>-note IS NOT INITIAL.
          IF note_flag = 1.
            wa_note-notetxt = 'NOTE :'.
            note_flag += 1.
          ENDIF.
          CONCATENATE <fs_presc_gyno_med>-medcinname ':' <fs_presc_gyno_med>-note INTO wa_note-notevalue SEPARATED BY space.
          APPEND wa_note TO it_note.
          CLEAR:  wa_note.
        ENDIF.
        APPEND wa_med_row  TO  lt_med_row.
      ENDLOOP.
      MOVE-CORRESPONDING lt_med_row    TO wa_xml-med_row.
      MOVE-CORRESPONDING it_note TO wa_xml-note.

      wa_xml-treat_main = <fs_presc_gyno_pdf>-treatmain.
      IF <fs_presc_gyno_pdf>-hosrequir = 'YES'.
        wa_xml-hr_yes = '1'.
        wa_xml-hr_no = '0'.
        wa_xml-host_stay = <fs_presc_gyno_pdf>-hosstay.
      ELSEIF <fs_presc_gyno_pdf>-hosrequir = 'NO'.
        wa_xml-hr_yes = '0'.
        wa_xml-hr_no = '1'.
      ENDIF.
*      SELECT SINGLE * FROM zvh_doctors WHERE doctorid = @<fs_presc_gyno_pdf>-Doctorid
*      INTO @DATA(doc_details).

      SELECT SINGLE * FROM zdoctor_sign WHERE doctoruserid = @<fs_presc_gyno_pdf>-zcreatedby INTO @DATA(user_details).
      SELECT SINGLE * FROM zvh_doctors WHERE doctorid = @user_details-doctorid
      INTO @DATA(doc_details).

      wa_xml-remarks = <fs_presc_gyno_pdf>-remarks.
      wa_xml-ifoth = <fs_presc_gyno_pdf>-ifothers.
      wa_xml-followdate = <fs_presc_gyno_pdf>-followdate.

      wa_xml-docname_f = doc_details-doctorname.
      wa_xml-degree = doc_details-doctordegree.
      wa_xml-reg_no = doc_details-doctorreg.

      wa_xml-date = sys_date.
      wa_xml-time = systime_local.

      SELECT SINGLE attachment FROM zdoctor_sign WHERE doctoruserid = @<fs_presc_gyno_pdf>-zcreatedby INTO @wa_xml-signature.


      DATA(lo_xml_conv2) = cl_sxml_string_writer=>create( type = if_sxml=>co_xt_xml10 ).
      CALL TRANSFORMATION zopd_doc_presc_gynaecology SOURCE root = wa_xml  RESULT XML lo_xml_conv2.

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

* Start Changes by Ishani Jana

        " Prepare form name based on location
        DATA(lv_form_name) = COND string( WHEN ls_patreg-zloc_detl = 'KOLKATA'
                                           THEN 'ZHIMS_DOC_GYNAECOLOGY'
                                          WHEN ls_patreg-zloc_detl = 'SILIGURI'
                                           THEN 'ZSL_GYNAECOLOGY' ).

        " Dynamically construct the endpoint string (Note the shorter URL path here)
        DATA(lv_endpoint1) = |https://adsrestapi-formsprocessing.cfapps.us10.hana.ondemand.com/v1/forms/{ lv_form_name }|.

* End Changes by Ishani Jana

      TRY.
          "create http destination by url; API endpoint for API sandbox
          DATA(lo_http_destination2_pres) =
            cl_http_destination_provider=>create_by_url( lv_endpoint1 ).           " Added by Ishani Jana
*            cl_http_destination_provider=>create_by_url( 'https://adsrestapi-formsprocessing.cfapps.us10.hana.ondemand.com/v1/forms/ZHIMS_DOC_GYNAECOLOGY' ).

          CLEAR lv_endpoint1.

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


      TRY.

          DATA(lv_endpoint2) = |https://adsrestapi-formsprocessing.cfapps.us10.hana.ondemand.com/v1/forms/{ lv_form_name }/templates/{ lv_form_name }|.   " Added by Ishani Jana

          "create http destination by url; API endpoint for API sandbox
          DATA(lo_http_destination3_pres) =
          cl_http_destination_provider=>create_by_url( lv_endpoint2 ).
*    cl_http_destination_provider=>create_by_url( 'https://adsrestapi-formsprocessing.cfapps.us10.hana.ondemand.com/v1/forms/ZHIMS_DOC_GYNAECOLOGY/templates/ZHIMS_DOC_GYNAECOLOGY' ).

          CLEAR lv_endpoint2.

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

      <fs_presc_gyno_pdf>-attachment = lv_pdf.
      <fs_presc_gyno_pdf>-mimetype = 'APPLICATION/PDF'.

      CONCATENATE 'Prescription' <fs_presc_gyno_pdf>-opdbill  '.PDF' INTO <fs_presc_gyno_pdf>-filename.


*      MODIFY it_presc_nephro FROM <fs_presc_nephro_pdf> TRANSPORTING attachment mimetype filename WHERE zuid EQ <fs_presc_nephro_pdf>-zuid.
*      MODIFY ENTITIES OF zhims_i_presc_nephro IN LOCAL MODE
*      ENTITY ZhimsIPrescNephro
*      UPDATE FIELDS ( attachment mimetype filename  )
*      WITH CORRESPONDING #( it_presc_nephro )
*      REPORTED DATA(report_pdf)
*      FAILED DATA(failed_pdf).

      MODIFY ENTITIES OF zhims_i_presc_gyno IN LOCAL MODE
      ENTITY zhimsiprescgyno
      UPDATE FIELDS (  attachment mimetype filename )
      WITH CORRESPONDING #( it_presc_gyno )
      REPORTED DATA(report_pdf)
      FAILED DATA(failed_pdf).

*    "Read changed data for action result
      READ ENTITIES OF zhims_i_presc_gyno IN LOCAL MODE
      ENTITY zhimsiprescgyno
      ALL FIELDS WITH
      CORRESPONDING #( keys )
      RESULT DATA(dis).
      result = VALUE #( FOR diss IN dis
               ( %tky   = diss-%tky
                 %param = diss ) ).

    ENDLOOP.

  ENDMETHOD.

  METHOD setpredefined_data.
    READ ENTITIES OF zhims_i_presc_gyno IN LOCAL MODE
 ENTITY zhimsiprescgyno ALL FIELDS WITH
 CORRESPONDING #( keys ) RESULT DATA(it_nursing).
    LOOP AT it_nursing INTO DATA(wa_nurse).

      SELECT SINGLE * FROM zvh_opd_bill WHERE opdbill = @wa_nurse-opdbill INTO @DATA(ls_pat_detl).
      SELECT SINGLE * FROM zopd_nurse_presc WHERE opdbill = @wa_nurse-opdbill INTO @DATA(ls_nur_detl).
      IF ls_nur_detl-painscore IS NOT INITIAL.
        DATA(pain_screen) = 'YES'.
      ENDIF.

      IF ls_nur_detl-doctorname = ls_pat_detl-doctorname.

        MODIFY ENTITIES OF zhims_i_presc_gyno IN LOCAL MODE
        ENTITY zhimsiprescgyno
        UPDATE FIELDS ( patientname gender patientid opddate doctorname doctorid age ageunit
                        payername phybp phytemp phyresp phyheight phyweight phypulse phybmi physpo2
                        phycapillary phyheadcircum phybodysufr  painscore painscrn phynote )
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
                        phytemp           =  ls_nur_detl-bodytemp
                        phyresp           =  ls_nur_detl-resprate
*                      PhyCharacter = ls_nur_detl- // Need clarity
                        phyheight         =  ls_nur_detl-height
                        phyweight         =  ls_nur_detl-weight
                        phypulse          =  ls_nur_detl-pulse
*                      phyrhythm         =  ls_nur_detl-resprate
                        phybmi            = ls_nur_detl-bmi
                        physpo2           =  ls_nur_detl-spo2
                        phycapillary      =  ls_nur_detl-capbldgluco
                        phyheadcircum     =  ls_nur_detl-headcircum
                        phybodysufr       = ls_nur_detl-bodysur
                        painscore         = ls_nur_detl-painscore
                        painscrn          = pain_screen
                        phynote           = ls_nur_detl-emrnote
                    %control  = VALUE #(
                        patientname      = if_abap_behv=>mk-on
                        gender           = if_abap_behv=>mk-on
                        patientid        = if_abap_behv=>mk-on
                        opddate          = if_abap_behv=>mk-on
                        doctorname       = if_abap_behv=>mk-on
                        doctorid         = if_abap_behv=>mk-on
                        age              = if_abap_behv=>mk-on
                        ageunit          = if_abap_behv=>mk-on
                        payername        = if_abap_behv=>mk-on
                        phybp            = if_abap_behv=>mk-on
                        phytemp          = if_abap_behv=>mk-on
                        phyresp          = if_abap_behv=>mk-on
                        phyheight        = if_abap_behv=>mk-on
                        phyweight        = if_abap_behv=>mk-on
                        phypulse         = if_abap_behv=>mk-on
*                      phyrhythm        = if_abap_behv=>mk-on
                        phybmi            = if_abap_behv=>mk-on
                        physpo2           = if_abap_behv=>mk-on
                        phycapillary      = if_abap_behv=>mk-on
                        phyheadcircum     = if_abap_behv=>mk-on
                        phybodysufr       = if_abap_behv=>mk-on
                        painscore         = if_abap_behv=>mk-on
                        painscrn          = if_abap_behv=>mk-on
                        phynote           = if_abap_behv=>mk-on

                         ) ) ).
      ENDIF.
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
    READ ENTITIES OF zhims_i_presc_gyno IN LOCAL MODE
      ENTITY zhimsiprescgyno ALL FIELDS WITH
      CORRESPONDING #( keys ) RESULT DATA(it_nursing).
    MODIFY ENTITIES OF zhims_i_presc_gyno IN LOCAL MODE
      ENTITY zhimsiprescgyno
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
    SELECT opdbill, slno, zuid FROM zpresc_gynmed_d
     FOR ALL ENTRIES IN @entities
     WHERE opdbill = @entities-opdbill
     AND zuid = @entities-zuid
      INTO TABLE @DATA(lt_tab).
    DATA lv_itemno TYPE zopd_doc_ser-slno.
    DATA lv_sk TYPE zopd_doc_ser-slno.
    DATA(lt_final_keys) = entities.
    LOOP AT lt_final_keys INTO DATA(ls_final_key) .

      SELECT MAX( slno ) FROM zpresc_gyno_med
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
          lv_sk = lv_sk + 1.
          ls_item-slno = lv_sk.
        ENDIF.


        ls_item-opdbill = ls_final_key-opdbill.
        ls_item-zuid = ls_final_key-zuid.
        APPEND VALUE #( %cid = ls_item-%cid  %is_draft = ls_item-%is_draft %key = ls_item-%key  ) TO mapped-zhims_i_gyno_med.

      ENDLOOP.
      CLEAR : lv_itemno_db.
    ENDLOOP.
  ENDMETHOD.

  METHOD fetchpreviousdata.

    READ ENTITIES OF zhims_i_presc_gyno IN LOCAL MODE
      ENTITY zhimsiprescgyno
      ALL FIELDS WITH
      CORRESPONDING #( keys ) RESULT DATA(it_data).

    LOOP AT it_data INTO DATA(wa_data).

      IF it_data[ 1 ]-predata = 'Yes'.

        SELECT patient_id FROM zopd_bill
        FOR ALL ENTRIES IN @keys
          WHERE opd_bill = @keys-opdbill
          INTO  @DATA(it_pat).
        ENDSELECT.

        SELECT * FROM zpresc_obst_gyno
        WHERE patientid  = @it_pat
        INTO TABLE @DATA(it_card).

        SORT it_card BY zcreatedat DESCENDING.

        READ TABLE it_card INDEX 1 INTO DATA(ls_card).

***-------------Child -----------------------------*


        READ ENTITIES OF zhims_i_presc_gyno IN LOCAL MODE
        ENTITY zhimsiprescgyno BY \_child
        ALL FIELDS
        WITH CORRESPONDING #( keys )
        RESULT DATA(lt_child).


        SELECT * FROM zdental_pres_med
        WHERE opd_bill = @ls_card-opd_bill
        INTO TABLE @DATA(it_item).

        SORT it_item BY slno ASCENDING.

*---------------------------------------Parent --------------------------------------
        MODIFY ENTITIES OF zhims_i_presc_gyno IN LOCAL MODE
    ENTITY zhimsiprescgyno
    UPDATE FIELDS ( chiefcomp  allergy histprstill  menarche  mensthist  dysmenorrhea  lmp  papsmear  contraception   obstetrichist previousdelv
      abortions  ectopicpreg molarpreg  iufd  lcb   painscrn  painscore painmanage    pastmedhist  familyhist     socialhist    currmedi
      abdmass       abdhernia     abdorgano            abdoth        brstappr      brsttender    brstnipple    brstmass      extgenitalia
     urethralmeatus urethra        vagina         cervix         bladder        uterus         adnexa         anusperineum  digirectal    pfdiagnosis
     treatinves    hosrequir     hosstay       treatmain     remarks        ifothers       followdate      )

      WITH VALUE #( ( %key      = wa_data-%key
                    %is_draft = wa_data-%is_draft

 chiefcomp          = ls_card-chief_comp
 allergy             = ls_card-allergy
 histprstill   = ls_card-hist_prst_ill
 menarche      = ls_card-menarche
 mensthist     = ls_card-menst_hist
 dysmenorrhea  = ls_card-dysmenorrhea
 lmp           = ls_card-lmp
 papsmear      = ls_card-pap_smear
 contraception = ls_card-contraception
 obstetrichist = ls_card-obstetric_hist
previousdelv   = ls_card-previous_delv
abortions      = ls_card-abortions
ectopicpreg    = ls_card-ectopic_preg
molarpreg      = ls_card-molar_preg
iufd           = ls_card-iufd
lcb            = ls_card-lcb
painscrn       = ls_card-pain_scrn
 painscore     = ls_card-pain_score
painmanage     = ls_card-pain_manage
pastmedhist    = ls_card-past_med_hist
familyhist     = ls_card-family_hist
socialhist     = ls_card-social_hist
currmedi       = ls_card-curr_medi
*phybp          = ls_card-phy_bp
*phytemp        = ls_card-phy_temp
*phyresp        = ls_card-phy_resp
*phypulse       = ls_card-phy_pulse
*phyrhythm      = ls_card-phy_rhythm
*phycharacter   = ls_card-phy_character
*phyheight      = ls_card-phy_height
*phyweight      = ls_card-phy_weight
*phybmi         = ls_card-phy_bmi
*genapper       = ls_card-gen_apper
abdmass        = ls_card-abd_mass
abdhernia      = ls_card-abd_hernia
abdorgano      = ls_card-abd_organo
abdscar        = ls_card-abd_scar
abdoth         = ls_card-abd_oth
brstappr       = ls_card-brst_appr
brsttender     = ls_card-brst_tender
brstnipple     = ls_card-brst_nipple
brstmass       = ls_card-brst_mass
extgenitalia   = ls_card-ext_genitalia
urethralmeatus = ls_card-urethral_meatus
urethra        = ls_card-urethra
vagina         = ls_card-vagina
cervix         = ls_card-cervix
bladder        = ls_card-bladder
uterus         = ls_card-uterus
adnexa         = ls_card-adnexa
anusperineum   = ls_card-anus_perineum
digirectal     = ls_card-digi_rectal
pfdiagnosis    = ls_card-pf_diagnosis
treatinves     = ls_card-treat_inves
hosrequir      = ls_card-hos_requir
hosstay        = ls_card-hos_stay
treatmain      = ls_card-treat_main
remarks        = ls_card-remarks
ifothers       = ls_card-ifother
followdate     = ls_card-followdate

%control  = VALUE #(

chiefcomp        = if_abap_behv=>mk-on
 allergy       = if_abap_behv=>mk-on
 histprstill   = if_abap_behv=>mk-on
 menarche      = if_abap_behv=>mk-on
 mensthist     = if_abap_behv=>mk-on
 dysmenorrhea  = if_abap_behv=>mk-on
 lmp           = if_abap_behv=>mk-on
 papsmear      = if_abap_behv=>mk-on
 contraception = if_abap_behv=>mk-on
 obstetrichist = if_abap_behv=>mk-on
previousdelv   = if_abap_behv=>mk-on
abortions      = if_abap_behv=>mk-on
ectopicpreg    = if_abap_behv=>mk-on
molarpreg      = if_abap_behv=>mk-on
iufd           = if_abap_behv=>mk-on
lcb            = if_abap_behv=>mk-on
painscrn       = if_abap_behv=>mk-on
 painscore     = if_abap_behv=>mk-on
painmanage     = if_abap_behv=>mk-on
pastmedhist    = if_abap_behv=>mk-on
familyhist     = if_abap_behv=>mk-on
socialhist     = if_abap_behv=>mk-on
currmedi       = if_abap_behv=>mk-on
*phybp          = if_abap_behv=>mk-on
*phytemp        = if_abap_behv=>mk-on
*phyresp        = if_abap_behv=>mk-on
*phypulse       = if_abap_behv=>mk-on
*phyrhythm      = if_abap_behv=>mk-on
*phycharacter   = if_abap_behv=>mk-on
*phyheight      = if_abap_behv=>mk-on
*phyweight      = if_abap_behv=>mk-on
*phybmi         = if_abap_behv=>mk-on
*genapper       = if_abap_behv=>mk-on
abdmass        = if_abap_behv=>mk-on
abdhernia      = if_abap_behv=>mk-on
abdorgano      = if_abap_behv=>mk-on
abdscar        = if_abap_behv=>mk-on
abdoth         = if_abap_behv=>mk-on
brstappr       = if_abap_behv=>mk-on
brsttender     = if_abap_behv=>mk-on
brstnipple     = if_abap_behv=>mk-on
brstmass       = if_abap_behv=>mk-on
extgenitalia   = if_abap_behv=>mk-on
urethralmeatus = if_abap_behv=>mk-on
urethra        = if_abap_behv=>mk-on
vagina         = if_abap_behv=>mk-on
cervix         = if_abap_behv=>mk-on
bladder        = if_abap_behv=>mk-on
uterus         = if_abap_behv=>mk-on
adnexa         = if_abap_behv=>mk-on
anusperineum   = if_abap_behv=>mk-on
digirectal     = if_abap_behv=>mk-on
pfdiagnosis    = if_abap_behv=>mk-on
treatinves     = if_abap_behv=>mk-on
hosrequir      = if_abap_behv=>mk-on
hosstay        = if_abap_behv=>mk-on
treatmain      = if_abap_behv=>mk-on
remarks        = if_abap_behv=>mk-on
ifothers       = if_abap_behv=>mk-on
followdate     = if_abap_behv=>mk-on

) ) ).

**-----------------------------WORKING CODE -------------------------------------------*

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

        MODIFY ENTITIES OF zhims_i_presc_gyno IN LOCAL MODE
          ENTITY zhimsiprescgyno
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
    DATA permission_request TYPE STRUCTURE FOR PERMISSIONS REQUEST zhims_i_presc_gyno.
    DATA reported_patient LIKE LINE OF reported-zhimsiprescgyno.
    DATA(description_permission_request) = CAST cl_abap_structdescr( cl_abap_typedescr=>describe_by_data_ref( REF #( permission_request-%field ) ) ).
    DATA(components_permission_request) = description_permission_request->get_components(  ).

    LOOP AT components_permission_request INTO DATA(component_permission_request).
      permission_request-%field-(component_permission_request-name) = if_abap_behv=>mk-on.
    ENDLOOP.

    " Get current field values
    READ ENTITIES OF zhims_i_presc_gyno IN LOCAL MODE
    ENTITY zhimsiprescgyno
      ALL FIELDS
      WITH CORRESPONDING #( keys )
      RESULT DATA(entities).

    LOOP AT entities INTO DATA(entity).

      GET PERMISSIONS ONLY INSTANCE FEATURES ENTITY zhims_i_presc_gyno
                FROM VALUE #( ( %key = entity-%key  ) )
                REQUEST permission_request
                RESULT DATA(permission_result)
                FAILED DATA(failed_permission_result)
                REPORTED DATA(reported_permission_result).

      LOOP AT components_permission_request INTO component_permission_request.

        "permission result for instances (field ( features : instance ) MandFieldInstfeat;) is stored in an internal table.
        "So we have to retrieve the information for the current entity
        "whereas the global information (field ( mandatory ) MandFieldBdef;) is stored in a structure

        IF ( ( permission_result-instances[ KEY entity opdbill = entity-opdbill zuid = entity-zuid  ]-%field-(component_permission_request-name) = if_abap_behv=>fc-f-mandatory OR
             permission_result-global-%field-(component_permission_request-name) = if_abap_behv=>fc-f-mandatory ) ) AND
             entity-(component_permission_request-name) IS INITIAL.

          APPEND VALUE #( %tky = entity-%tky ) TO failed-zhimsiprescgyno.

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

          APPEND reported_patient  TO reported-zhimsiprescgyno.

        ENDIF.
      ENDLOOP.

    ENDLOOP.


  ENDMETHOD.

ENDCLASS.
