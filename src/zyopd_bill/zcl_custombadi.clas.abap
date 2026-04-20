CLASS zcl_custombadi DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.

    INTERFACES if_badi_interface .
    INTERFACES if_losn_ser_num_int_create .
  PROTECTED SECTION.
  PRIVATE SECTION.
ENDCLASS.



CLASS ZCL_CUSTOMBADI IMPLEMENTATION.


  METHOD if_losn_ser_num_int_create~get_serial_numbers.
    TRY.
        cl_numberrange_buffer=>get_instance(
        )->if_numberrange_buffer~number_get_main_memory(
        EXPORTING iv_object = 'ZOPD_NO'
                  iv_interval = '01'
                  iv_quantity = CONV #( serial_number_assignment-numberofserialnumbers )
        IMPORTING ev_number = FINAL(number)           ).
      CATCH cx_number_ranges INTO FINAL(nr_exc).
        RAISE EXCEPTION TYPE cx_losn_ser_num_int_create
          EXPORTING
            previous = nr_exc.
    ENDTRY.
    DO serial_number_assignment-numberofserialnumbers TIMES.
      FINAL(condensed_material) = condense( serial_number_assignment-material ).
      FINAL(condensed_material_len) = strlen( condensed_material ).
      FINAL(substring_len) = nmin( val1 = condensed_material_len
                                     val2 = 6 ).
      FINAL(substring_offset) = nmax( val1 = condensed_material_len - 6
                                        val2 = 0 ).
      FINAL(last_6_char_of_material) = substring( val = condensed_material
                                                  len = substring_len
                                                  off = substring_offset ).

      TYPES char_8 TYPE c LENGTH 8.
      FINAL(number_as_char) = CONV char_8( number - sy-index + 1 ).
      FINAL(new_serial_number) = |{ last_6_char_of_material }{ number_as_char ALPHA = IN }|.
      INSERT VALUE #( serialnumber = new_serial_number )
        INTO TABLE serial_numbers_out.
    ENDDO.
  ENDMETHOD.
ENDCLASS.
