"use client";

import { Children, Fragment, type CSSProperties, type ReactNode } from "react";
import { useInView } from "../hooks/useInView";
import "./Flow.css";

interface FlowProps {
  /** Always stack the boxes. By default they sit side by side from 768px up. */
  vertical?: boolean;
  children: ReactNode;
}

interface NodeProps {
  step?: number;
  title: string;
  children?: ReactNode;
}

// Position in the reveal sequence: box, arrow, box, arrow, ...
const order = (value: number) => ({ "--olb-order": value }) as CSSProperties;

export function Flow({ vertical = false, children }: FlowProps) {
  const { ref, inView } = useInView<HTMLOListElement>();
  const className = ["olb-flow", vertical && "olb-flow--vertical", inView && "is-in"]
    .filter(Boolean)
    .join(" ");

  return (
    <ol ref={ref} className={className}>
      {Children.toArray(children).map((child, index) => (
        <Fragment key={index}>
          {index > 0 && (
            <li className="olb-link" style={order(index * 2 - 1)} aria-hidden="true">
              <span className="olb-link-track" />
            </li>
          )}
          <li className="olb-item" style={order(index * 2)}>
            {child}
          </li>
        </Fragment>
      ))}
    </ol>
  );
}

export function Node({ step, title, children }: NodeProps) {
  return (
    <div className="olb-node">
      {step != null && <span className="olb-node-step">{step}</span>}
      <h3 className="olb-node-title">{title}</h3>
      {children && <p className="olb-node-text">{children}</p>}
    </div>
  );
}
