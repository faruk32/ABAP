CLASS zcl_zbillhead DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.
    INTERFACES if_oo_adt_classrun.
  PROTECTED SECTION.
  PRIVATE SECTION.
ENDCLASS.



CLASS ZCL_ZBILLHEAD IMPLEMENTATION.


  METHOD if_oo_adt_classrun~main.
    DATA: ls_zbill_head_ty TYPE zbill_head_ty,
          lt_zbill_head_ty TYPE TABLE OF zbill_head_ty.
    lt_zbill_head_ty = VALUE #(
    ( billhead = 'IPD charges' billsubhead = '' )
    ( billhead = 'Bed Charges' billsubhead = '' )
    ( billhead = 'Dr. Fees' billsubhead = '' )
    ( billhead = 'Surgical Procedures' billsubhead = '' )
    ( billhead = 'Pharmacy' billsubhead = '' )
    ( billhead = 'Implants' billsubhead = '' )
    ( billhead = 'Equipment procedure' billsubhead = '' )
    ( billhead = 'Other Charges' billsubhead = '' )
    ( billhead = 'Pharmacy Refund' billsubhead = '' )
    ( billhead = 'MISC & BEDSIDE Procd' billsubhead = '' )
    ( billhead = 'Package' billsubhead = '' )
    ( billhead = 'Consumable Refund' billsubhead = '' )
    ( billheadid = 1 billhead = 'Investigations' billsubhead = 'Pathology test' )
    ( billheadid = 2 billhead = 'Investigations' billsubhead = 'Package' )
    ( billheadid = 3 billhead = 'Investigations' billsubhead = 'BREAK' )
    ( billheadid = 4 billhead = 'Investigations' billsubhead = 'AUDIOMETRY' )
    ( billheadid = 5 billhead = 'Investigations' billsubhead = 'RADIOLOGY TEST' )
    ( billheadid = 6 billhead = 'Investigations' billsubhead = 'CARDIOLOGY' )
    ( billheadid = 7 billhead = 'Investigations' billsubhead = 'PULMONOLOGY' )
    ( billheadid = 8 billhead = 'Investigations' billsubhead = 'Radiation Oncology' )
    ( billheadid = 9 billhead = 'Investigations' billsubhead = 'NEUROLOGY' )
    ( billheadid = 10 billhead = 'Investigations' billsubhead = 'Nuclear Medicine' )
    ( billheadid = 11 billhead = 'Investigations' billsubhead = 'GAS' )
    ( billheadid = 12 billhead = 'Investigations' billsubhead = 'ENT' )
    ( billheadid = 1 billhead = 'Opertaion Charges' billsubhead = 'Operation Charges' )
    ( billheadid = 2 billhead = 'Opertaion Charges' billsubhead = 'Theatre Charges' )
    ( billheadid = 3 billhead = 'Opertaion Charges' billsubhead = 'Anaesthesist Fees' )
    ( billheadid = 4 billhead = 'Opertaion Charges' billsubhead = 'Surgeon Fees' )
    ( billheadid = 5 billhead = 'Opertaion Charges' billsubhead = 'Cons/Dis/Medicines' )
    ( billheadid = 6 billhead = 'Opertaion Charges' billsubhead = 'Equipment Charges' )
    ( billheadid = 7 billhead = 'Opertaion Charges' billsubhead = 'Sundries' )
    ( billheadid = 8 billhead = 'Opertaion Charges' billsubhead = 'Anaesthetic Gas' )
    ( billheadid = 9 billhead = 'Opertaion Charges' billsubhead = 'Implant Charges' )
    ( billheadid = 10 billhead = 'Opertaion Charges' billsubhead = 'Assitant Fees' )
    ( billheadid = 11 billhead = 'Opertaion Charges' billsubhead = 'Other Specialist Fee' )
    ( billheadid = 12 billhead = 'Opertaion Charges' billsubhead = 'Special Consumables' )
    ( billheadid = 13 billhead = 'Opertaion Charges' billsubhead = 'Laser Charge' )
     ).
    MODIFY zbill_head_ty FROM TABLE @lt_zbill_head_ty.
    COMMIT WORK.

    out->write( 'done...' ).

  ENDMETHOD.
ENDCLASS.
