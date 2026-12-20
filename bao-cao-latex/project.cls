\NeedsTeXFormat{LaTeX2e}
\ProvidesClass{hcmuit-thesis}
\DeclareOption*{\PassOptionsToClass{\CurrentOption}{memoir}}
\ProcessOptions\relax
\LoadClass[12pt,a4paper]{memoir}

% Require package
% XeTeX/Tectonic: font Unicode có đủ glyph tiếng Việt, giống Times (thay mathptmx + T5)
\RequirePackage{anyfontsize}
\RequirePackage{amsmath}
\RequirePackage{fontspec}
\setmainfont{texgyretermes}[
  Extension=.otf,
  UprightFont=*-regular,
  BoldFont=*-bold,
  ItalicFont=*-italic,
  BoldItalicFont=*-bolditalic]
\setmonofont{lmmonolt10}[
  Extension=.otf,
  UprightFont=*-regular,
  BoldFont=*-bold,
  ItalicFont=*-oblique,
  BoldItalicFont=*-boldoblique,
  Scale=0.95]
\RequirePackage{geometry,graphicx,indentfirst,setspace}
\RequirePackage{tikz}
\RequirePackage[center]{caption}
\RequirePackage{fancyhdr,hyperref}
\hypersetup{urlcolor=blue,linkcolor=black,citecolor=black,colorlinks=true} 
\RequirePackage[english,vietnamese]{babel} % tiếng Việt là ngôn ngữ chính (Mục lục, Hình, Bảng)

% Set command to provide param 
\newcommand{\@upperuniname}{}
\newcommand{\upperuniname}[1]{\renewcommand{\@upperuniname}{#1}}
\newcommand{\@uniname}{}
\newcommand{\uniname}[1]{\renewcommand{\@uniname}{#1}}
\newcommand{\@deptname}{}
\newcommand{\deptname}[1]{\renewcommand{\@deptname}{#1}}
\newcommand{\@reporttype}{ĐỒ ÁN CHUYÊN NGÀNH}
\newcommand{\reporttype}[1]{\renewcommand{\@reporttype}{#1}}
\newcommand{\@stumajor}{}
\newcommand{\stumajor}[1]{\renewcommand{\@stumajor}{#1}}
\renewcommand{\@title}{}
\newcommand{\@titleen}{}
\newcommand{\titleen}[1]{\renewcommand{\@titleen}{#1}}
\newcommand{\@defcouncil}{Council}
\newcommand{\defcouncil}[1]{\renewcommand{\@defcouncil}{#1}}
\newcommand{\@supervisor}{}
\newcommand{\supervisor}[1]{\renewcommand{\@supervisor}{#1}}
\newcommand{\@supervisorname}{}
\newcommand{\supervisorname}[1]{\renewcommand{\@supervisorname}{#1}}
\newcommand{\@secretary}{Secretary}
\newcommand{\secretary}[1]{\renewcommand{\@secretary}{#1}}
\newcommand{\@instruction}{GIẢNG VIÊN HƯỚNG DẪN}
\newcommand{\instruction}[1]{\renewcommand{\@instruction}{#1}}
\newcommand{\@stuname}{}
\newcommand{\stuname}[1]{\renewcommand{\@stuname}{#1}}
\newcommand{\@stunamewithid}{}
\newcommand{\stunamewithid}[1]{\renewcommand{\@stunamewithid}{#1}}
\newcommand{\@reportplace}{TP. HỒ CHÍ MINH}
\newcommand{\reportplace}[1]{\renewcommand{\@reportplace}{#1}}
\newcommand{\@reporttime}{}
\newcommand{\reporttime}[1]{\renewcommand{\@reporttime}{#1}}


\renewcommand{\headrulewidth}{0.3pt}
\renewcommand{\footrulewidth}{0pt}
\renewcommand{\large}{\fontsize{15}{15}\selectfont}
\renewcommand{\Large}{\fontsize{20}{20}\selectfont}
\renewcommand{\arraystretch}{1.2}
\usetikzlibrary{calc}
\geometry{
  paper=a4paper,
  left=3cm,
  right=2cm,
  vmargin=2cm,
  includeheadfoot=true,
  headheight=30pt
}
\OnehalfSpacing
\raggedbottom

% Set depth of numbering for sections and table of contents
\setsecnumdepth{subsection}
\settocdepth{section} % mục lục chỉ tới \section

% Set numwidths
\setlength{\cfttablenumwidth}{3em}
\setlength{\cftfigurenumwidth}{3em}
\AtBeginDocument{\renewcommand*\bibname{Tài liệu tham khảo}}

\hypersetup{
  colorlinks=true,
  linkcolor=black,
  citecolor=blue,
  urlcolor=blue
}

\pagestyle{fancy}
\fancyhf{}

\def\coverpage{%
  \thispagestyle{empty}
  \begingroup
  \centering
  \setlength{\parindent}{0pt}
  \setlength{\parskip}{0pt}
  \vspace*{0.6cm}
  {\fontsize{17}{23}\selectfont \@upperuniname\par
   \@uniname\par}
  \vspace{1.5cm}
  \includegraphics[width=4.8cm]{graphics/logo-uit.jpg}\par
  \vspace{1.5cm}
  {\large Môn học: \@reporttype\par}
  \vspace{1cm}
  \hrule height 0.5mm
  \vspace{0.4cm}
  {\fontsize{21}{27}\selectfont\bfseries \@title\par}
  \vspace{0.4cm}
  \hrule height 0.5mm
  \vspace{1.5cm}
  \begin{minipage}[t]{0.62\linewidth}
    \raggedright\large\@stunamewithid
  \end{minipage}\hfill
  \begin{minipage}[t]{0.36\linewidth}
    \raggedleft\large\emph{\@supervisor}\\[0.5em]
    \@supervisorname
  \end{minipage}\par
  \vfill
  \endgroup
  \clearpage
}

\providecommand{\phantomsection}{}
\newenvironment{preface}[1]{
  \vspace*{\stretch{2}}
  {\noindent \bfseries \Huge \#1}
  \begin{center}
    \thispagestyle{plain}
    \phantomsection \addcontentsline{toc}{chapter}{\#1}
  \end{center}
}{
  \vspace*{\stretch{5}}
}