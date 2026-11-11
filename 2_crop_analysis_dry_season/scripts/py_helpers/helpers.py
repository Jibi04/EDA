import pandas as pd
import matplotlib.pyplot as plt
import seaborn as sns
import numpy as np
from scipy import stats

def create_bar(
    categories, 
    values, 
    title='Bar chart', 
    xlabel = 'Categories', 
    ylabel = 'values' ,
    title_font = '15',
    label_font = '12',
    text_font = '12',
    figsize = (8, 5),
    text: str | None = None,
    va = 'bottom',
    ha = 'center',
    color = 'skyblue'
):
    """
    Creates a bar chart using Matplotlib.
    
    :param categories: List of category names (strings)
    :param values: List of numeric values corresponding to categories
    :param title: Chart title
    :param xlabel: X-axis label
    :param ylabel: Y-axis label
    """
    if not isinstance(categories, list) or not isinstance(values, list):
        raise TypeError("Categories and Values must be lists")
    if len(categories) != len(values):
        raise ValueError("Categories and Values must have equal number of entries.")
    if not all(isinstance(val, (float, int)) for val in values):
        raise ValueError("All values must be floats or integers")

    fig, ax = plt.subplots(figsize=figsize)
    ax.bar(categories, values, color=color)
    ax.set_ylabel(ylabel, fontsize = label_font)
    ax.set_xlabel(xlabel, fontsize = label_font)
    ax.set_title(title, fontsize = title_font)
    if text:
        ax.text(1,1, text, fontsize=text_font, va=va, ha=ha)

    plt.show()

def create_scatter(
    x_data,
    y_data,
    x_label: str,
    y_label: str,
    title: str,
    c: str ='blue',
    marker: str='o',
    edgecolors: str='black',
    s=100,
    alpha=.7,
    grid: bool = True,
    figsize=(8, 6),
    fontsize_title=15,
    fontsize_label=12,
    linestyle='-',
    scale_axis: bool = False
):
    try:
        x = np.array(x_data, dtype=float)
        y = np.array(y_data, dtype=float)
    except ValueError:
        raise ValueError("x_data and y_data must contain numeric values only.")
        return

    if x.shape != y.shape:
        raise ValueError("x_data and y_data must have the same shape.")
    fig, ax = plt.subplots(figsize=figsize)
    
    ax.scatter(x, y, c=c, marker=marker, edgecolors=edgecolors, s=s, alpha=alpha)
    ax.set_title(title, fontsize=fontsize_title)
    ax.set_xlabel(x_label, fontsize=fontsize_label)
    ax.set_ylabel(y_label, fontsize=fontsize_label)

    if scale_axis:
        ax.set_xscale('log')
        ax.set_yscale('log')
        
    if grid:
        ax.grid(True, linestyle=linestyle, alpha=.5)
        
    plt.show()

def line_plot(x, figsize = (5, 7), set_xscale: bool = False, set_yscale: bool = False):
    """
    Creates a basic line plot
        :param x: numpy array or pandas series
        :figsize: tuple[int, int] - size of figure
        :set_xscale: bool - scale x axis, default = False
        :set_yscale: bool - scale y axis, default = False
    """
    fig, ax = plt.subplots(figsize = figsize)
    ax.plot(
        x
    )
    
    if set_xscale:
        ax.set_xscale('log')
    if set_yscale: 
        ax.set_yscale('log')
        
    plt.show()
    
def transform_log1p(x: pd.Series | np.array):
    return np.log1p(x)

def single_variable_distributions(
    x: pd.Series | np.array, 
    title, bins: int=40, 
    scale_axis: bool = False,
    figsize = (10, 8)
):
    """
    Creates a boxplot and hisplot using matplotlib.
        :param x: pandas series or numpy array
        :param title: title of plot
        :param scale_axis: bool - scale axes, default = False
        :figsize: tuple[int, int] - size of figure
    """
    fig, axes = plt.subplots(1, 2, figsize=figsize)
    axes[0].boxplot(x)
    axes[0].set_title("Boxplot distribution " + title)
    
    axes[1].hist(x, bins=bins)
    axes[1].set_title("Histogram distribution " + title)
    axes[1].set_ylabel("Frequency")

    if scale_axis:
        for j in range(2):
            axes[j].set_yscale('log')
            axes[j].set_xscale('log')

    plt.tight_layout()
    plt.show()


def get_outlier_bounds(x: np.array) -> tuple[float, float, float]:
    """
    returns the lowerbound, upperbound and IQR
        :param x: numpy array or pandas series.
    """
    q1_x = np.percentile(x, 25)
    q3_x = np.percentile(x, 75)
    IQR_x = q3_x - q1_x
    lower_x = q1_x - 1.5 * IQR_x
    upper_x = q3_x + 1.5 * IQR_x

    return (lower_x, upper_x, IQR_x)