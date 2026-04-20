CLASS zcl_formapp DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.
   CLASS-METHODS get_form_pdf
    IMPORTING
     iv_document TYPE zchar10
     RETURNING VALUE(rv_forrmbase64) TYPE ze_xstring.
  PROTECTED SECTION.
  PRIVATE SECTION.
ENDCLASS.



CLASS ZCL_FORMAPP IMPLEMENTATION.


  METHOD get_form_pdf.

  DATA: it_data TYPE zhims_i_hsn_code.
  SELECT SINGLE * FROM zhims_i_hsn_code
  WHERE hsn = @iv_document
  INTO @it_data.

*  DATA:
*        fm_name TYPE rs,
*        fpname TYPE fp,
*        fp_docparams TYPE .

  ENDMETHOD.
ENDCLASS.
