CLASS zcl_itab_aggregation DEFINITION
  PUBLIC FINAL
  CREATE PUBLIC.

  PUBLIC SECTION.
    TYPES group TYPE c LENGTH 1.
    TYPES: BEGIN OF initial_numbers_type,
             group  TYPE group,
             number TYPE i,
           END OF initial_numbers_type,
           initial_numbers TYPE STANDARD TABLE OF initial_numbers_type WITH EMPTY KEY.

    TYPES: BEGIN OF aggregated_data_type,
             group   TYPE group,
             count   TYPE i,
             sum     TYPE i,
             min     TYPE i,
             max     TYPE i,
             average TYPE f,
           END OF aggregated_data_type,
           aggregated_data TYPE STANDARD TABLE OF aggregated_data_type WITH EMPTY KEY.

    METHODS perform_aggregation
      IMPORTING initial_numbers        TYPE initial_numbers
      RETURNING VALUE(aggregated_data) TYPE aggregated_data.

ENDCLASS.


CLASS zcl_itab_aggregation IMPLEMENTATION.
  METHOD perform_aggregation.
    LOOP AT initial_numbers INTO DATA(initial_number)
         GROUP BY ( group = initial_number-group ) INTO DATA(group_key).

      DATA(aggregated_line) = VALUE aggregated_data_type( group = group_key-group ).

      LOOP AT GROUP group_key INTO DATA(group_member).

        IF aggregated_line-count = 0.
          aggregated_line-min = group_member-number.
          aggregated_line-max = group_member-number.
        ELSE.
          IF group_member-number < aggregated_line-min.
            aggregated_line-min = group_member-number.
          ENDIF.

          IF group_member-number > aggregated_line-max.
            aggregated_line-max = group_member-number.
          ENDIF.
        ENDIF.

        aggregated_line-count += 1.
        aggregated_line-sum   += group_member-number.

      ENDLOOP.

      " check the count first to avoid division by zero error dump
      IF aggregated_line-count > 0.
        aggregated_line-average = CONV f( aggregated_line-sum ) / aggregated_line-count.
      ENDIF.

      INSERT aggregated_line INTO TABLE aggregated_data.

    ENDLOOP.
  ENDMETHOD.
ENDCLASS.
