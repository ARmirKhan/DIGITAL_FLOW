#! /usr/bin/python3
import sys
import logging
import logging.handlers
import textwrap
import argparse

import TextColor

AP = argparse.ArgumentParser(add_help=False)
AP.add_argument('--show-args', action='store_true', 
                help='Print command arguments Namespace variable'
                )
AP.add_argument('--log-filename', default=None, metavar='FILENAME',
                help='Log file name'
                )
AP.add_argument('--log-fill-column', type=int, default=-1, metavar='NUM',
                help='Fill column for wrapping long log, -1 means no wrapping.' 
                )

AP.add_argument('--log-header-level-id', action='store_true',
                dest='header_level_id', default=True,
                help='Add level identification into log header.' 
                )
AP.add_argument('--log-header-no-level-id', action='store_false',
                dest='header_level_id', 
                help='Remove level identification from log header.' 
                )

AP.add_argument('--log-header-time', action='store_true',
                dest='header_time', default=True,
                help='Add time stamp into log header.' 
                )
AP.add_argument('--log-header-no-time', action='store_false',
                dest='header_time', 
                help='Remove time stamp from log header.' 
                )

AP.add_argument('--log-header-process', action='store_true',
                dest='header_process', default=False,
                help='Add process info into log header.' 
                )
AP.add_argument('--log-header-no-process', action='store_false',
                dest='header_process', 
                help='Remove process info from log header.' 
                )

AP.add_argument('--log-header-thread', action='store_true',
                dest='header_thread', default=False,
                help='Add thread info into log header.' 
                )
AP.add_argument('--log-header-no-thread', action='store_false',
                dest='header_thread', 
                help='Remove thread info from log header.' 
                )


AP.add_argument('--log-header-name', action='store_true',
                dest='header_name', default=True,
                help='Add logger name into log header.' 
                )
AP.add_argument('--log-header-no-name', action='store_false',
                dest='header_name', 
                help='Remove logger name from log header.' 
                )

AP.add_argument('--log-header-lineno', action='store_true',
                dest='header_lineno', default=False,
                help='Add filename with absolute path and line number into log header.' 
                )
AP.add_argument('--log-header-no-lineno', action='store_false',
                dest='header_lineno', 
                help='Remove filename with absolute path and line number from log header.' 
                )

AP.add_argument('--log-screen-level', default='INFO',
                choices=['notset', 'NOTSET', 'debug', 'DEBUG', 'info', 'INFO', 
                         'warning', 'WARNING', 'error', 'ERROR'], 
                help='Minimal level of log output on screen'
                )
AP.add_argument('--log-file-level', default='NOTSET',
                choices=['notset', 'NOTSET', 'debug', 'DEBUG', 'info', 'INFO', 
                         'warning', 'WARNING', 'error', 'ERROR'], 
                help='Minimal level of log output in file'
                )


def addLoggingLevel(levelName, levelNum, methodName=None):
    """
    Comprehensively adds a new logging level to the `logging` module and the
    currently configured logging class.

    `levelName` becomes an attribute of the `logging` module with the value
    `levelNum`. `methodName` becomes a convenience method for both `logging`
    itself and the class returned by `logging.getLoggerClass()` (usually just
    `logging.Logger`). If `methodName` is not specified, `levelName.lower()` is
    used.

    To avoid accidental clobberings of existing attributes, this method will
    raise an `AttributeError` if the level name is already an attribute of the
    `logging` module or if the method name is already present 

    Example
    -------
    >>> addLoggingLevel('TRACE', logging.DEBUG - 5)
    >>> logging.getLogger(__name__).setLevel("TRACE")
    >>> logging.getLogger(__name__).trace('that worked')
    >>> logging.trace('so did this')
    >>> logging.TRACE
    5

    """
    if not methodName:
        methodName = levelName.lower()

    if hasattr(logging, levelName):
       raise AttributeError('{} already defined in logging module'.format(levelName))
    if hasattr(logging, methodName):
       raise AttributeError('{} already defined in logging module'.format(methodName))
    if hasattr(logging.getLoggerClass(), methodName):
       raise AttributeError('{} already defined in logger class'.format(methodName))

    # This method was inspired by the answers to Stack Overflow post
    # http://stackoverflow.com/q/2183233/2988730, especially
    # http://stackoverflow.com/a/13638084/2988730
    def logForLevel(self, message, *args, **kwargs):
        if self.isEnabledFor(levelNum):
            self._log(levelNum, message, args, **kwargs)
    def logToRoot(message, *args, **kwargs):
        logging.log(levelNum, message, *args, **kwargs)

    logging.addLevelName(levelNum, levelName)
    setattr(logging, levelName, levelNum)
    setattr(logging.getLoggerClass(), methodName, logForLevel)
    setattr(logging, methodName, logToRoot)


LOGGING_LEVEL_ORIGIN = logging.INFO+1

addLoggingLevel("ORIGIN", LOGGING_LEVEL_ORIGIN)

# logging.addLevelName(DEBUG_LEVEL_ORIGIN, "ORIGIN")
# def origin(self, message, *args, **kws):
#     # Yes, logger takes its '*args' as 'args'.
#     self._log(DEBUG_LEVEL_ORIGIN, message, args, **kws) 
# logging.Logger.origin = origin    

class LevelFilter (logging.Filter):
    """
    It filters out records that is over 'level'. 
    """
    def __init__(self, minl=logging.NOTSET, maxl=logging.CRITICAL):  
        self.min_level = minl
        self.max_level = maxl
    def filter(self, record):   
        if self.min_level <= record.levelno <= self.max_level:
            return True
        else:
            return False

text_color = TextColor.TextColor()

class ScreenLevelColorFilter(logging.Filter):
    def filter(self, record):
        if record.levelno == logging.WARNING or record.levelno == logging.CRITICAL:
            record.msg = text_color.default_red(record.msg)
        elif record.levelno == logging.WARNING:
            record.msg = text_color.default_magenta(record.msg)
        return True


def LogWrapper(msg, fill_column=-1):
    wrapped_lines = list()
    if fill_column > 0:
        for line in msg.splitlines():
            start = 0
            column = 0
            while True:
                column = line.find(' ', start)
                if column == -1:
                    wrapped_lines.append(line)
                    break
                elif column >= fill_column:
                    wrapped_lines.append(line[0:column])
                    line = line[column+1:]
                    start = 0
                    column = 0
                else:
                    start = column+1
        return '\n'.join(wrapped_lines)
    else:
        return msg


class IndentLineFilter (logging.Filter):
    def __init__(self, fill_column=-1):
        self.fill_column = fill_column
        
    def filter(self, record):
        msg = LogWrapper(record.msg, self.fill_column)
        record.msg = msg.replace('\n', '\n'+' ' * 9)
        return 1

class WrapperFilter (logging.Filter):
    def __init__ (self, fill_column=-1):
        self.fill_column = fill_column
        self.wrapper = textwrap.TextWrapper(width=self.fill_column, 
                                            break_long_words=False,
                                            break_on_hyphens=False)

    def filter(self, record):
        if self.fill_column > 0:
            self.lines = self.wrapper.wrap(record.getMessage())
            record.msg = ('\n').join(self.lines)
        return 1



def CreatePlainFormatter(args):
    header_level_id = '{levelname:8s}:' if args.header_level_id else ''
    header_time     = '({asctime:s}):' if args.header_time else ''
    header_process  = '{processName:s}({process:d}):' if args.header_process else ''
    header_thread   = '{threadName:s}({thread:d}):' if args.header_thread else ''
    header_name     = '{name:s}:' if args.header_name else ''
    header_lineno   = '{pathname:s}:{lineno:d}:' if args.header_lineno else ''
    header          = header_level_id + header_time  + header_name + header_process + header_thread + header_lineno
    format_string = header + '{message:s}'
    return format_string


def CreateFileHandler(args, filename, mode="w"):
    h = logging.FileHandler(filename, mode=mode, delay=True)
    format_string = CreatePlainFormatter(args)
    plain_formatter=logging.Formatter(format_string, style='{')
    h.setFormatter(plain_formatter)
    return h


def Setup(args):
    args.log_screen_level = args.log_screen_level.upper()
    args.log_file_level   = args.log_file_level.upper()
    
    format_string   = CreatePlainFormatter(args)
    plain_formatter = logging.Formatter(format_string, style='{')

    if args.show_args:
        print(args) 

    
    # Filter is duplicated on different handler because root logger's
    # filter will not be used by other logger. 
    root_logger = logging.getLogger()
    root_logger.setLevel(logging.NOTSET)

    # logging use handler in order,
    # record.msg processed by previous handler will propagate to
    # next handler. File handler doesn't need color, so it is
    # the first handler of root_logger. 
    if args.log_filename:
        file_hdl = logging.handlers.RotatingFileHandler(filename=args.log_filename, 
                                                        mode='a', maxBytes=0, 
                                                        backupCount=5)
        file_hdl.setFormatter(plain_formatter)
        file_hdl.addFilter(IndentLineFilter(args.log_fill_column))
        file_hdl.setLevel(args.log_file_level)
        file_hdl.doRollover()
        root_logger.addHandler(file_hdl)


    warn_format_string = text_color.default_magenta(format_string)
    warn_formatter     = logging.Formatter(warn_format_string, style='{')
    screen_warn_hdl = logging.StreamHandler(stream=sys.stdout)
    screen_warn_hdl.setLevel(args.log_screen_level)
    screen_warn_hdl.setFormatter(warn_formatter)
    screen_warn_hdl.addFilter(LevelFilter(logging.WARNING, logging.WARNING))
    if not args.log_filename:
        screen_warn_hdl.addFilter(IndentLineFilter(args.log_fill_column)) 

    err_format_string = text_color.default_red(format_string)
    err_formatter     = logging.Formatter(err_format_string, style='{')
    screen_err_hdl = logging.StreamHandler(stream=sys.stdout)
    screen_err_hdl.setLevel(args.log_screen_level)
    screen_err_hdl.setFormatter(err_formatter)
    screen_err_hdl.addFilter(LevelFilter(logging.ERROR))
    if not args.log_filename:
        screen_err_hdl.addFilter(IndentLineFilter(args.log_fill_column)) 
    

    screen_origin_hdl = logging.StreamHandler(stream=sys.stdout)
    screen_origin_hdl.setLevel(args.log_screen_level)
    screen_origin_hdl.addFilter(LevelFilter(logging.ORIGIN, logging.ORIGIN))


    screen_hdl = logging.StreamHandler(stream=sys.stdout)
    screen_hdl.setLevel(args.log_screen_level)
    screen_hdl.setFormatter(plain_formatter)
    screen_hdl.addFilter(LevelFilter(logging.NOTSET, logging.INFO))
    if not args.log_filename:
        screen_hdl.addFilter(IndentLineFilter(args.log_fill_column)) 

    root_logger.addHandler(screen_hdl)
    root_logger.addHandler(screen_origin_hdl)
    root_logger.addHandler(screen_warn_hdl)
    root_logger.addHandler(screen_err_hdl)
    



if __name__ == '__main__':
    args = AP.parse_args()
    
    Setup(args)

    # msg = '/a/very/very/very/very/very/very/very/very/very/very/very/long/path/name/that/forces/override/wrap  message debug message debug message debug message debug message debug message debug message debug message debug message debug message debug message debug message debug message debug message debug message debug message'
    # r = LogWrapper(msg, 50)
    # print(r)
    

    root_logger=logging.getLogger('main')
    x = root_logger.getChild('x')
    y = root_logger.getChild("y")
    z = y.getChild('z')

    root_logger.debug('/a/very/very/very/very/very/very/very/very/very/very/very/long/path/name/that/forces/override/wrap  message debug message debug message debug message debug message debug message debug message debug message debug message debug message debug message debug message debug message debug message debug message debug message')

    root_logger.debug('/a/very/very/very/very/very/very/very/very/very/very/very/long/path/name/that/forces/override/wrap message debug message debug message debug message debug message debug message debug message debug message debug message debug message debug message debug message debug message debug message debug message debug message')

    z.error('/a/very/very/very/very/very/very/very/very/very/very/very/long/path/name/that/forces/with/newline\nmessage\ndebug message debug message debug message debug\nmessage debug message debug message debug message debug message debug\nmessage debug message debug message\ndebug message debug message debug message debug message')    

    z.error('multiple\nline\nmessge\nwith\nshort\nlines')
    x.info("Info from Y")
    y.warning('hh')
    z.critical('kkakak')

    logging.info('sidididididi')
