CLASS zcl_bed_gst_handler DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.
    CLASS-METHODS: gst_handler
      IMPORTING
        bedid                 TYPE zbed_id
        admid                 TYPE zadm_id
      RETURNING
        VALUE(gst_adjust_amt) TYPE zamount,
      gst_handler_admission
        IMPORTING
          bedid                 TYPE zbed_id
          payer                 TYPE zpayer
          payerid               TYPE zadm_id
        RETURNING
          VALUE(gst_adjust_amt) TYPE zamount.


  PROTECTED SECTION.
  PRIVATE SECTION.
ENDCLASS.



CLASS ZCL_BED_GST_HANDLER IMPLEMENTATION.


  METHOD gst_handler.
    DATA: lv_cgst    TYPE zkbetr VALUE '2.5',
          lv_sgst    TYPE zkbetr VALUE '2.5',
          lv_taxable TYPE zamount,
          lv_gst_amt TYPE zamount.
    DATA: cgst_adjust_amt TYPE zamount.
    DATA: sgst_adjust_amt TYPE zamount.
    TYPES lr_ratetype TYPE RANGE OF zbedrate_type.
    DATA: lt_ratetype TYPE    lr_ratetype.

    lt_ratetype = VALUE lr_ratetype(
                                    LET s = 'I'
                                        o = 'EQ'
                                    IN sign   = s
                                       option = o
                                       ( low = 'ICU' )
                                       ( low = 'ITU' )
                                      ).
    SELECT SINGLE * FROM zipd_adm
                      WHERE adm_id = @admid
                      INTO @DATA(ls_admission).

    SELECT SINGLE * FROM zbed_master WHERE bedid = @bedid AND payer = @ls_admission-payer AND uhid = @ls_admission-payerid
      INTO @DATA(bed_details).
    IF bed_details IS INITIAL.

      SELECT SINGLE * FROM zbed_master WHERE bedid = @bedid AND payer = @ls_admission-payer AND uhid IS INITIAL
        INTO @bed_details.
    ENDIF.
    IF bed_details-ratetype  NOT IN lt_ratetype..
      IF bed_details-rate GE 5000.
        lv_taxable =  bed_details-rate  .
      ENDIF.
      cgst_adjust_amt = (   lv_taxable * ( ( lv_cgst )  / 100 ) ).
      sgst_adjust_amt = (   lv_taxable * ( ( lv_cgst )  / 100 ) ).
      gst_adjust_amt = cgst_adjust_amt + sgst_adjust_amt.

    ENDIF.
  ENDMETHOD.


  METHOD gst_handler_admission.
    DATA: lv_cgst    TYPE zkbetr VALUE '2.5',
          lv_sgst    TYPE zkbetr VALUE '2.5',
          lv_taxable TYPE zamount,
          lv_gst_amt TYPE zamount.
    DATA: cgst_adjust_amt TYPE zamount.
    DATA: sgst_adjust_amt TYPE zamount.
    TYPES lr_ratetype TYPE RANGE OF zbedrate_type.
    DATA: lt_ratetype TYPE    lr_ratetype.

    lt_ratetype = VALUE lr_ratetype(
                                    LET s = 'I'
                                        o = 'EQ'
                                    IN sign   = s
                                       option = o
                                       ( low = 'ICU' )
                                       ( low = 'ITU' )
                                      ).


    SELECT SINGLE * FROM zbed_master WHERE bedid = @bedid AND payer = @payer AND uhid = @payerid
      INTO @DATA(bed_details).
    IF bed_details IS INITIAL.

      SELECT SINGLE * FROM zbed_master WHERE bedid = @bedid AND payer = @payer AND uhid IS INITIAL
        INTO @bed_details.
    ENDIF.
    IF bed_details-ratetype NOT IN lt_ratetype..
      IF bed_details-rate GE 5000.
        lv_taxable =  bed_details-rate  .
      ENDIF.
      cgst_adjust_amt = (   lv_taxable * ( ( lv_cgst )  / 100 ) ).
      sgst_adjust_amt = (   lv_taxable * ( ( lv_cgst )  / 100 ) ).
      gst_adjust_amt = cgst_adjust_amt + sgst_adjust_amt.
    ENDIF.
  ENDMETHOD.
ENDCLASS.
