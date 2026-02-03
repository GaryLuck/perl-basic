#!/usr/bin/perl
use strict;
use warnings;

# Tiny BASIC Interpreter
# Supports: PRINT, LET, GOTO, IF, END, DIM, and interpreter commands

my %program = ();      # Store program lines
my %variables = ();    # Store variables A-Z
my %arrays = ();       # Store arrays
my $running = 0;       # Execution flag
my $pc = 0;            # Program counter

# Initialize variables A-Z to 0
foreach my $letter ('A'..'Z') {
    $variables{$letter} = 0;
}

print "Tiny BASIC Interpreter\n";
print "Commands: LOAD, SAVE, RUN, LIST, NEW, QUIT\n";
print "Statements: PRINT, LET, GOTO, IF, END, DIM\n\n";

# Main interpreter loop
while (1) {
    print "> " unless $running;
    my $line = <STDIN>;
    last unless defined $line;
    chomp $line;
    $line =~ s/^\s+|\s+$//g;  # Trim whitespace
    
    next if $line eq '';
    
    # Check if it's a numbered line (program line)
    if ($line =~ /^(\d+)\s+(.+)$/) {
        my ($line_num, $statement) = ($1, $2);
        $program{$line_num} = $statement;
        next;
    }
    
    # Process immediate commands
    my $cmd = uc($line);
    
    if ($cmd eq 'RUN') {
        run_program();
    } elsif ($cmd eq 'LIST') {
        list_program();
    } elsif ($cmd eq 'NEW') {
        new_program();
    } elsif ($cmd eq 'QUIT') {
        print "Goodbye!\n";
        last;
    } elsif ($cmd =~ /^LOAD\s+(.+)$/) {
        load_program($1);
    } elsif ($cmd =~ /^SAVE\s+(.+)$/) {
        save_program($1);
    } else {
        # Try to execute as immediate statement
        eval { execute_statement($line); };
        print "Error: $@\n" if $@;
    }
}

sub run_program {
    # Initialize variables
    foreach my $letter ('A'..'Z') {
        $variables{$letter} = 0;
    }
    %arrays = ();
    
    $running = 1;
    my @line_numbers = sort { $a <=> $b } keys %program;
    
    return unless @line_numbers;
    
    my $index = 0;
    while ($index < @line_numbers) {
        my $line_num = $line_numbers[$index];
        my $statement = $program{$line_num};
        
        my $jump;
        my $error;
        {
            local $@;
            eval {
                $jump = execute_statement($statement);
            };
            $error = $@;
        }
        
        if ($error) {
            print "Error at line $line_num: $error";
            last;
        }
        
        if (defined $jump) {
            if ($jump eq 'END') {
                last;
            } else {
                # Find the index of the target line
                my $found = 0;
                for (my $i = 0; $i < @line_numbers; $i++) {
                    if ($line_numbers[$i] == $jump) {
                        $index = $i;
                        $found = 1;
                        last;
                    }
                }
                unless ($found) {
                    print "Error at line $line_num: Line $jump not found\n";
                    last;
                }
                next;
            }
        }
        
        $index++;
    }
    
    $running = 0;
}

sub execute_statement {
    my ($statement) = @_;
    $statement =~ s/^\s+|\s+$//g;
    
    # PRINT statement
    if ($statement =~ /^PRINT\s+(.+)$/i) {
        my $args = $1;
        my @parts = parse_print_args($args);
        my $first = 1;
        foreach my $part (@parts) {
            print " " unless $first;
            $first = 0;
            if ($part =~ /^"(.*)"$/) {
                print $1;
            } else {
                print evaluate_expression($part);
            }
        }
        print "\n";
        return undef;
    }
    
    # LET statement
    if ($statement =~ /^LET\s+([A-Z])(?:\[(.+?)\])?\s*=\s*(.+)$/i) {
        my ($var, $index_expr, $expr) = (uc($1), $2, $3);
        my $value = evaluate_expression($expr);
        
        if (defined $index_expr) {
            # Array assignment
            my $index = evaluate_expression($index_expr);
            die "Array $var not declared\n" unless exists $arrays{$var};
            die "Array index out of bounds\n" if $index < 0 || $index >= $arrays{$var}{size};
            $arrays{$var}{data}[$index] = $value;
        } else {
            # Variable assignment
            $variables{$var} = $value;
        }
        return undef;
    }
    
    # GOTO statement
    if ($statement =~ /^GOTO\s+(\d+)$/i) {
        return $1;
    }
    
    # IF statement
    if ($statement =~ /^IF\s+(.+?)\s+THEN\s+(.+)$/i) {
        my ($condition, $then_part) = ($1, $2);
        if (evaluate_condition($condition)) {
            return execute_statement($then_part);
        }
        return undef;
    }
    
    # END statement
    if ($statement =~ /^END$/i) {
        return 'END';
    }
    
    # DIM statement
    if ($statement =~ /^DIM\s+([A-Z])\[(\d+)\]$/i) {
        my ($var, $size) = (uc($1), $2);
        $arrays{$var} = {
            size => $size,
            data => [(0) x $size]
        };
        return undef;
    }
    
    die "Unknown statement: $statement\n";
}

sub parse_print_args {
    my ($args) = @_;
    my @parts = ();
    my $current = '';
    my $in_string = 0;
    
    for (my $i = 0; $i < length($args); $i++) {
        my $char = substr($args, $i, 1);
        
        if ($char eq '"') {
            $in_string = !$in_string;
            $current .= $char;
        } elsif ($char eq ',' && !$in_string) {
            push @parts, $current if $current ne '';
            $current = '';
        } else {
            $current .= $char;
        }
    }
    
    push @parts, $current if $current ne '';
    
    return map { s/^\s+|\s+$//g; $_ } @parts;
}

sub evaluate_condition {
    my ($condition) = @_;
    
    # Parse relational operators
    if ($condition =~ /^(.+?)\s*(=|<>|<=|>=|<|>)\s*(.+)$/) {
        my ($left, $op, $right) = ($1, $2, $3);
        my $left_val = evaluate_expression($left);
        my $right_val = evaluate_expression($right);
        
        if ($op eq '=') { return $left_val == $right_val; }
        elsif ($op eq '<>') { return $left_val != $right_val; }
        elsif ($op eq '<') { return $left_val < $right_val; }
        elsif ($op eq '>') { return $left_val > $right_val; }
        elsif ($op eq '<=') { return $left_val <= $right_val; }
        elsif ($op eq '>=') { return $left_val >= $right_val; }
    }
    
    die "Invalid condition: $condition\n";
}

sub evaluate_expression {
    my ($expr) = @_;
    $expr =~ s/^\s+|\s+$//g;
    
    # Handle array access
    $expr =~ s/([A-Z])\[(.+?)\]/get_array_element($1, $2)/ge;
    
    # Replace variables with their values
    $expr =~ s/([A-Z])/\$variables{$1}/g;
    
    # Evaluate the expression
    my $result = eval $expr;
    die "Expression error: $@\n" if $@;
    
    return int($result);
}

sub get_array_element {
    my ($var, $index_expr) = @_;
    my $index = evaluate_expression($index_expr);
    
    die "Array $var not declared\n" unless exists $arrays{$var};
    die "Array index out of bounds\n" if $index < 0 || $index >= $arrays{$var}{size};
    
    return $arrays{$var}{data}[$index];
}

sub list_program {
    my @line_numbers = sort { $a <=> $b } keys %program;
    foreach my $line_num (@line_numbers) {
        print "$line_num $program{$line_num}\n";
    }
}

sub new_program {
    %program = ();
    %arrays = ();
    foreach my $letter ('A'..'Z') {
        $variables{$letter} = 0;
    }
    print "Program cleared.\n";
}

sub load_program {
    my ($filename) = @_;
    $filename =~ s/^\s+|\s+$//g;
    
    open my $fh, '<', $filename or die "Cannot open file: $!\n";
    
    %program = ();
    while (my $line = <$fh>) {
        chomp $line;
        $line =~ s/^\s+|\s+$//g;
        next if $line eq '';
        
        if ($line =~ /^(\d+)\s+(.+)$/) {
            my ($line_num, $statement) = ($1, $2);
            $program{$line_num} = $statement;
        }
    }
    
    close $fh;
    print "Program loaded from $filename\n";
}

sub save_program {
    my ($filename) = @_;
    $filename =~ s/^\s+|\s+$//g;
    
    open my $fh, '>', $filename or die "Cannot create file: $!\n";
    
    my @line_numbers = sort { $a <=> $b } keys %program;
    foreach my $line_num (@line_numbers) {
        print $fh "$line_num $program{$line_num}\n";
    }
    
    close $fh;
    print "Program saved to $filename\n";
}
